return function(H)
    local s,c=H.state,H.config
    local f=s.factory
    function H.startFactory(source,open)
        local now=os.clock()
        if not c.factory or f.active or now-f.lastTrigger<360 then return end
        f.active=true; f.lastTrigger=now; f.opens=now+(open and 0 or 30); f.deadline=f.opens+300
        f.seen=false; f.missing=nil; f.lastHum=nil
        H.notify("Factory raid",source)
        H.updatePriority()
    end
    function H.endFactory(reason,confirmed)
        if confirmed then f.lastEnd=os.clock() end
        if not f.active then return end
        f.active=false; f.lastHum=nil; f.seen=false; f.missing=nil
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
        if c.factory and not f.active and H.enemy("Core") then H.startFactory("Core detected",true) end
        if f.active and os.clock()>=f.deadline then H.endFactory("Raid timeout",false) end
    end
    function H.factoryStep(v)
        if not f.active then return end
        if f.lastHum and f.lastHum.Health<=0 then s.counts.cores+=1; H.endFactory("Core destroyed",true); return end
        local o,h,r=H.enemy("Core")
        if o then
            f.seen=true; f.missing=nil; f.lastHum=h
            H.status("factory","Attacking core"); H.status("coreHP",string.format("Core HP: %.0f / %.0f",h.Health,h.MaxHealth))
            H.attack(o,r,v); return
        end
        if f.seen then
            f.missing=f.missing or os.clock()
            if os.clock()-f.missing>8 then H.endFactory("Core no longer detected",false) end
            return
        end
        local _,p=H.char()
        if p and (p.Position-c.factoryPos).Magnitude>15 then H.status("factory","Flying to factory"); H.fly(c.factoryPos,v)
        else H.status("factory","Waiting for core") end
    end
end
