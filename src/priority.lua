return function(H)
    local s,c=H.state,H.config
    function H.updatePriority()
        local wanted=s.mode
        if H.bossSafetyNeeded() then wanted="BossSafety"
        elseif H.factorySafetyNeeded() then wanted="FactorySafety"
        elseif c.factory and s.factory.active then wanted="Factory"
        elseif s.gacha.busy and c.gacha then wanted="Gacha"
        elseif H.storeReady() then wanted="Store"
        elseif c.collect and H.nearestFruit() then wanted="Fruit"
        elseif H.gachaReady() then wanted="Gacha" end
        if wanted~=s.priority then
            s.priority=wanted; s.epoch+=1; H.stop(); H.status("priority","Priority: "..wanted)
        end
    end
    function H.setMode(m)
        s.mode=s.mode==m and "None" or m
        if s.mode=="Chest" then s.lastExplore=os.clock() end
        if s.mode~="Level" then s.boss.selected=nil; s.boss.retryAt=0 end
        H.updatePriority()
    end
    function H.shutdown(reason)
        if not s.running then return end
        warn("[Hub STOP]",reason or "Unspecified","Runtime:",math.floor(os.clock()-(s.startedAt or os.clock())),"Priority:",s.priority)
        s.running=false; s.epoch+=1
        pcall(H.stop); pcall(H.restoreClip); pcall(H.restoreSeat)
        for _,conn in ipairs(s.connections) do pcall(function() conn:Disconnect() end) end
        table.clear(s.connections)
    end
    function H.startLoops()
        s.startedAt=s.startedAt or os.clock()
        task.spawn(function()
            while s.running do
                task.wait(60)
                if not s.running then break end
                local ok,err=pcall(function()
                    H.pruneConnections()
                    print("[Hub heartbeat] Runtime:",H.fmt(os.clock()-s.startedAt),"Mode:",s.mode,"Priority:",s.priority,"Worker:",s.workerJob or "Ready","Step age:",math.floor(os.clock()-(s.workerLastStep or os.clock())),"Connections:",#s.connections)
                end)
                if not ok then warn("[Hub heartbeat]",err) end
            end
        end)
        task.spawn(function()
            while s.running do
                local ok,e=pcall(function() H.factoryWatch(); H.updatePriority() end)
                if not ok then warn("[Watchdog]",e) end
                task.wait(0.25)
            end
        end)
        task.spawn(function()
            while s.running do
                local ok,e=pcall(H.scan)
                if not ok then warn("[Scanner]",e) end
                task.wait(6)
            end
        end)
        task.spawn(function()
            while s.running do
                local ok,e=pcall(function() H.updateUI(); H.clean() end)
                if not ok then warn("[UI]",e) end
                task.wait(1)
            end
        end)
        s.workerLastStep=os.clock()
        local jobs={BossSafety=H.bossSafetyStep,FactorySafety=H.factorySafetyStep,Factory=H.factoryStep,Store=H.storeStep,Fruit=H.collectStep,Gacha=H.gachaStep,Level=H.levelStep,Chest=H.chestStep,Explore=H.exploreStep}
        task.spawn(function()
            while s.running do
                local ok,e=pcall(function()
                    H.updatePriority()
                    local job=jobs[s.priority]
                    s.workerLastStep=os.clock()
                    s.workerJob=s.priority
                    if job then job(s.epoch) end
                    s.workerLastStep=os.clock()
                    s.workerJob=nil
                end)
                if not ok then
                    s.workerError=tostring(e)
                    s.workerLastStep=os.clock()
                    s.workerJob=nil
                    warn("[Hub 2.8]",e)
                    pcall(H.releaseBossPose)
                    if not s.boss.retreating then s.boss.engaged=nil; s.boss.attackState=nil end
                    if not s.factory.retreating then s.factory.engaged=false; s.factory.attackState=nil end
                    H.status("movement","Error; retrying; see F9")
                    task.wait(1)
                end
                task.wait(0.25)
            end
        end)
    end
end
