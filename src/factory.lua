return function(H)
    local s,c=H.state,H.config
    local f=s.factory
    function H.startFactory(source,open)
        local now=os.clock()
        if not c.factory or f.active or now-f.lastTrigger<360 then return end
        f.active=true; f.lastTrigger=now; f.opens=now+(open and 0 or 30); f.deadline=f.opens+300
        f.seen=false; f.missing=nil; f.lastHum=nil; f.attackState=nil; f.retreating=false; f.engaged=false; f.corePos=nil
        H.notify("Factory raid",source)
        H.updatePriority()
    end
    function H.endFactory(reason,confirmed)
        if confirmed then f.lastEnd=os.clock() end
        if not f.active then return end
        f.active=false; f.lastHum=nil; f.seen=false; f.missing=nil; f.engaged=false; f.retreating=false; f.attackState=nil; H.releaseBossPose()
        H.status("factory",reason); H.status("coreHP","Core HP: --")
        H.log("Factory: "..reason)
        H.updatePriority()
    end
    local function inspect(t)
        if not s.running or type(t)~="string" then return end
        local n=t:lower()
        if n:find("breaching the factory",1,true) then H.startFactory("Announcement",false)
        elseif n:find("factory",1,true) and (n:find("destroyed",1,true) or n:find("malfunctioned",1,true) or n:find("failed",1,true)) then H.endFactory("Raid ended",true) end
    end
    function H.startFactoryListeners()
        pcall(function() H.connect(H.chat.MessageReceived,function(m) if m.TextSource==nil then inspect(m.Text) end end) end)
        local watched=setmetatable({},{__mode="k"})
        local function watch(o)
            if not o:IsA("TextLabel") or o:IsDescendantOf(H.ui.gui) or watched[o] then return end
            watched[o]=true
            H.connect(o:GetPropertyChangedSignal("Text"),function() inspect(o.Text) end)
        end
        for _,o in ipairs(H.pg:GetDescendants()) do watch(o) end
        H.connect(H.pg.DescendantAdded,function(o)
            watch(o)
            if o:IsA("TextLabel") and not o:IsDescendantOf(H.ui.gui) then inspect(o.Text) end
        end)
    end
    function H.factoryWatch()
        if c.factory and not f.active and H.enemy("Core","Factory Core") then H.startFactory("Core detected",true) end
        if f.active and os.clock()>=f.deadline then H.endFactory("Raid timeout",false) end
    end
    function H.factorySafetyNeeded()
        if not f.active or not f.engaged then return false end
        local _,_,h=H.char()
        if not h or h.Health<=0 or h.MaxHealth<=0 then return false end
        if h.Health/h.MaxHealth<c.bossRetreatHP then f.retreating=true end
        return f.retreating==true
    end
    function H.factorySafetyStep(v)
        local _,r,h=H.char()
        if not f.active or not r or not h or h.Health<=0 or h.MaxHealth<=0 then
            f.engaged=false; f.retreating=false; return
        end
        H.releaseBossPose()
        local _,_,root=H.enemy("Core","Factory Core")
        local origin=root and root.Position or f.corePos or c.factoryPos
        local d=r.Position-origin
        local flat=Vector3.new(d.X,0,d.Z)
        local hp=h.Health/h.MaxHealth
        H.status("factory","HP recovery: "..math.floor(hp*100).."%")
        if flat.Magnitude<c.bossRetreatDistance-15 then
            if flat.Magnitude<1 then flat=Vector3.new(0,0,1) end
            local p=origin+flat.Unit*(c.bossRetreatDistance+25)
            H.fly(Vector3.new(p.X,r.Position.Y,p.Z),v)
        elseif hp>=c.bossResumeHP then
            f.retreating=false; f.engaged=false; f.attackState=nil
            H.status("factory","HP recovered; resuming")
        else task.wait(0.25) end
    end
    function H.factoryStep(v)
        if not f.active then return end
        if f.lastHum and f.lastHum.Health<=0 then s.counts.cores+=1; H.endFactory("Core destroyed",true); return end
        local o,h,r=H.enemy("Core","Factory Core")
        if o then
            f.seen=true; f.missing=nil; f.lastHum=h; f.engaged=true; f.corePos=r.Position
            if H.factorySafetyNeeded() then H.updatePriority(); return end
            H.status("factory","Attacking core"); H.status("coreHP",string.format("Core HP: %.0f / %.0f",h.Health,h.MaxHealth))
            H.attack(o,r,v); return
        end
        if f.seen then
            H.releaseBossPose()
            f.missing=f.missing or os.clock()
            if os.clock()-f.missing>8 then H.endFactory("Core no longer detected",false) end
            return
        end
        local _,p=H.char()
        if p and (p.Position-c.factoryPos).Magnitude>15 then H.status("factory","Flying to factory"); H.fly(c.factoryPos,v)
        else H.status("factory","Waiting for core") end
    end
end
