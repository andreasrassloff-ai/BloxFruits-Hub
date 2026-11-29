return function(H)
    local s,c=H.state,H.config
    local f=s.factory
    function H.startFactory(source,open)
        local now=os.clock()
        if (c.sea~=2 and c.sea~=3) or not c.factory or f.active or now-f.lastTrigger<360 then return end
        f.active=true; f.lastTrigger=now; f.opens=now+(open and 0 or (c.sea==3 and 20 or 30)); f.deadline=f.opens+300
        f.seen=false; f.missing=nil; f.lastHum=nil; f.attackState=nil; f.retreating=false; f.engaged=false; f.corePos=nil
        H.notify(c.sea==3 and "Castle Raid" or "Factory raid",source)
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
        if c.sea==3 then
            if n:find("pirates have been spotted approaching the castle",1,true) then H.startFactory("Castle raid announcement",false)
            elseif n:find("pirates have stopped raiding",1,true) or n:find("pirates have been defeated",1,true)
                or n:find("pirate raid has ended",1,true) then H.endFactory("Castle Raid ended",true) end
            return
        end
        if n:find("breaching the factory",1,true) then H.startFactory("Announcement",false)
        elseif n:find("factory",1,true) and (n:find("destroyed",1,true) or n:find("malfunctioned",1,true) or n:find("failed",1,true)) then H.endFactory("Raid ended",true) end
    end
    function H.startFactoryListeners()
        if c.sea~=2 and c.sea~=3 then return end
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
        if c.sea==2 and c.factory and not f.active and H.enemy("Core","Factory Core") then H.startFactory("Core detected",true) end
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
    local function raidEnemy()
        local folder=H.world:FindFirstChild("Enemies")
        local _,playerRoot=H.char()
        if not folder then return end
        local best,bestHum,bestRoot,dist
        for _,o in ipairs(folder:GetChildren()) do
            if o:IsA("Model") then
                local n=o.Name:lower()
                local h=o:FindFirstChildOfClass("Humanoid")
                local r=o:FindFirstChild("HumanoidRootPart")
                if h and r and h.Health>0 and (r.Position-c.factoryPos).Magnitude<900
                    and not n:find("rip_indra",1,true) and not n:find("raid boss",1,true)
                    and not n:find("elite",1,true) and not n:find("diablo",1,true)
                    and not n:find("urban",1,true) and not n:find("deandre",1,true) then
                    local d=playerRoot and (r.Position-playerRoot.Position).Magnitude or 0
                    if not dist or d<dist then best,bestHum,bestRoot,dist=o,h,r,d end
                end
            end
        end
        return best,bestHum,bestRoot
    end
    local function castleStep(v)
        if not f.active then return end
        local _,p=H.char()
        if not p then return end
        if (p.Position-c.factoryPos).Magnitude>1000 then
            H.status("factory","Flying to Castle on the Sea")
            H.fly(c.factoryPos,v)
            return
        end
        if f.lastHum and f.lastHum.Health<=0 then
            s.counts.raidKills=(s.counts.raidKills or 0)+1
            f.lastHum=nil; f.engaged=false
        end
        local o,h,r=raidEnemy()
        if o then
            f.seen=true; f.missing=nil; f.lastHum=h; f.engaged=true; f.corePos=r.Position
            if H.factorySafetyNeeded() then H.updatePriority(); return end
            H.status("factory","Castle Raid: "..o.Name)
            H.status("coreHP",string.format("Pirate HP: %.0f / %.0f",h.Health,h.MaxHealth))
            H.attack(o,r,v)
        else
            H.releaseBossPose()
            f.engaged=false
            if f.seen then
                f.missing=f.missing or os.clock()
                if os.clock()-f.missing>20 then H.endFactory("No raid pirates detected",false); return end
            end
            H.status("factory","Waiting for raid pirates")
            if (p.Position-c.factoryPos).Magnitude>100 then H.fly(c.factoryPos,v) end
            task.wait(0.5)
        end
    end
    function H.factoryStep(v)
        if c.sea==3 then return castleStep(v) end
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
