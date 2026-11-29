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
    function H.shutdown()
        if not s.running then return end
        s.running=false; s.epoch+=1; H.stop(); H.restoreClip(); H.restoreSeat()
        for _,conn in ipairs(s.connections) do conn:Disconnect() end
    end
    function H.startLoops()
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
                local ok,e=pcall(function() H.clean(); H.updateUI() end)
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
