return function(H)
    local s,c=H.state,H.config
    local U={}; H.ui=U
    local function new(class,parent,props)
        local o=Instance.new(class)
        for k,v in pairs(props) do o[k]=v end
        o.Parent=parent; return o
    end
    local function round(o) new("UICorner",o,{CornerRadius=UDim.new(0,8)}) end
    local white=Color3.fromRGB(235,235,245)
    local gold=Color3.fromRGB(255,210,90)
    local green=Color3.fromRGB(125,255,170)
    local purple=Color3.fromRGB(180,130,255)
    local red=Color3.fromRGB(255,110,110)
    local function label(parent,text,size,pos,color)
        return new("TextLabel",parent,{Text=text,Size=size,Position=pos,TextColor3=color or white,BackgroundTransparency=1,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextSize=13,Font=Enum.Font.Gotham})
    end
    local function button(parent,text,size,pos,fn)
        local o=new("TextButton",parent,{Text=text,Size=size,Position=pos,BackgroundColor3=Color3.fromRGB(42,40,58),TextColor3=white,TextSize=13,Font=Enum.Font.GothamBold,BorderSizePixel=0})
        round(o); H.connect(o.MouseButton1Click,fn); return o
    end
    local buttons={}
    local closeConnection
    function H.buildUI(recovery)
        if closeConnection then closeConnection:Disconnect(); closeConnection=nil end
        table.clear(buttons)
        table.clear(U)
        s.minimized=false
        if not recovery then
            for _,n in ipairs({"SecondSeaHub","CustomFruitNotifier","AutoBossV21"}) do local old=H.pg:FindFirstChild(n); if old then old:Destroy() end end
        end
        U.gui=new("ScreenGui",H.pg,{Name="SecondSeaHub",ResetOnSpawn=false,DisplayOrder=100})
        local frame=new("Frame",U.gui,{Size=UDim2.fromOffset(440,690),Position=UDim2.fromOffset(25,30),BackgroundColor3=Color3.fromRGB(18,20,28),Active=true,Draggable=true,BorderSizePixel=0}); round(frame)
        U.frame=frame
        local title=label(frame,(({[1]="FIRST SEA HUB",[2]="SECOND SEA HUB",[3]="THIRD SEA HUB"})[c.sea] or "BLOX FRUITS HUB").." | V2.8.29",UDim2.fromOffset(340,40),UDim2.fromOffset(12,0),purple); title.TextSize=16
        local body=new("ScrollingFrame",frame,{Position=UDim2.fromOffset(0,40),Size=UDim2.fromOffset(440,650),CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4})
        new("UIListLayout",body,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
        new("UIPadding",body,{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,12),PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)})
        local order=0
        local function row(h)
            order+=1; return new("Frame",body,{Size=UDim2.new(1,-4,0,h),LayoutOrder=order,BackgroundTransparency=1})
        end
        local function line(key,text,color,h)
            h=h or 25; local l=label(row(h),text,UDim2.new(1,0,1,0),UDim2.fromOffset(0,0),color)
            if key then U[key]=l end; return l
        end
        local function heading(text,color) local l=line(nil,text,color,28); l.TextSize=15; l.Font=Enum.Font.GothamBold end
        local function wide(text,fn) return button(row(32),text,UDim2.new(1,0,1,0),UDim2.fromOffset(0,0),fn) end
        local function setting(key,title,after)
            local o=wide(title,function() c[key]=not c[key]; if after then after() end; H.updatePriority() end)
            buttons[key]={o=o,title=title}
        end
        local function mode(m,title)
            buttons[m]={o=wide(title,function() H.setMode(m) end),title=title,mode=true}
        end
        local mini
        mini=button(frame,"-",UDim2.fromOffset(28,26),UDim2.fromOffset(362,7),function()
            s.minimized=not s.minimized; body.Visible=not s.minimized; frame.Size=UDim2.fromOffset(440,s.minimized and 40 or 690); mini.Text=s.minimized and "+" or "-"
        end)
        local closeUntil=0
        local closeButton
        closeButton=button(frame,"X",UDim2.fromOffset(28,26),UDim2.fromOffset(400,7),function()
            closeUntil=os.clock()+5
            closeButton.Text="?"
            H.log("Close requested: press F8 within 5s to stop")
            H.notify("Close Hub","Press F8 within 5 seconds to confirm")
            task.delay(5,function()
                if closeButton.Parent and os.clock()>=closeUntil then closeButton.Text="X" end
            end)
        end)
        closeConnection=H.connect(game:GetService("UserInputService").InputBegan,function(input)
            if input.KeyCode==Enum.KeyCode.F8 and os.clock()<closeUntil then
                H.shutdown("User confirmed close")
                U.gui:Destroy()
            end
        end)
        local ownGui=U.gui
        H.connect(ownGui.Destroying,function()
            if s.running and U.gui==ownGui then
                s.guiLost=true
                warn("[Hub UI LOST]","Destroyed","Runtime:",H.fmt(os.clock()-(s.startedAt or os.clock())))
            end
        end)
        line("session","Connected: --"); line("server","Server age: unknown"); line("priority","Priority: None",green)
        heading(c.sea==3 and "CASTLE RAID" or c.sea==2 and "FACTORY" or "SEA EVENTS",red); if c.sea==2 or c.sea==3 then setting("factory",c.sea==3 and "Auto Castle Raid" or "Auto Factory",function() if not c.factory then H.endFactory("Disabled",false) end end) end
        line("factoryTimer","Next Factory: Unknown",gold); line("factory","Waiting for announcement"); line("coreHP","Core HP: --")
        line("factoryAttack","Core M1: idle",nil,35); line("factoryHover","Core hover: idle",nil,35)
        if c.sea==2 or c.sea==3 then wide((c.sea==3 and "Confirm Castle Raid End" or "Confirm Factory End"),function() s.factory.lastEnd=os.clock() end) end
        heading("FRUITS",green); setting("collect","Auto Collect Fruit"); setting("autoStore","Auto Store Fruit"); setting("dropFull","Drop if Storage Full"); line("store","Store: idle",nil,35); line("storeStats","Stored: 0 | Dropped: 0"); line("collect","Waiting for fruit"); line("fruitCount","Detected: 0"); line("espStatus","ESP: initializing",nil,35); line("fruitTimer","Next Fruit: Unknown",gold)
        setting("alerts","Alerts"); setting("esp","Fruit ESP",function() for o in pairs(s.fruits) do if c.esp then H.marker(o) else H.removeMarker(o) end end end)
        wide("Confirm Fruit Spawn",function() s.lastFruit=os.clock(); s.fruitAlerted=false end)
        U.interval=wide("Spawn interval",function() c.fruitInterval=c.fruitInterval==2700 and 3600 or 2700; s.fruitAlerted=false end)
        local tabs=row(32)
        for i,name in ipairs({"Fruits","History","Chest Memory"}) do button(tabs,name,UDim2.fromScale(0.32,1),UDim2.fromScale((i-1)*0.34,0),function() s.view=name end) end
        U.list=new("ScrollingFrame",row(145),{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(24,26,36),BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y})
        new("UIListLayout",U.list,{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
        heading("GACHA",purple); setting("gacha","Auto Buy Random Fruit")
        line("gachaTimer","Next Roll: Unknown",gold); line("balance","Beli: --"); line("price","Estimated price: --"); line("lastFruit","Last fruit: None",green); line("gacha","Inactive",nil,35)
        heading("CHESTS AND EXPLORATION",gold); mode("Chest","Auto Chest"); mode("Explore","Auto Explore")
        setting("highValue","High Value"); setting("fullMap","Full Map")
        setting("noClip","No Clip",function() if not c.noClip then H.restoreClip() end end)
        U.speed=wide("Speed: "..c.speed,function()
            local i=table.find(c.speeds,c.speed) or 1; c.speed=c.speeds[i%#c.speeds+1]
        end)
        wide("Clear Memory",function() s.memory={}; s.retries={} end)
        wide("Reset Route",function() H.generateRoute(); if s.priority=="Chest" or s.priority=="Explore" then s.epoch+=1; H.stop() end end)
        heading("AUTO LEVEL / QUEST FARM",red); mode("Level","Auto Level / Quest Farm"); line("farmLevel","Your level: --"); line("levelSource","Source: --",nil,35)
        U.weapon=wide("Weapon: "..c.weapon,function()
            local seen,tools={},{"Equipped Fruit"}
            for o in pairs(H.inventory()) do
                if H.isCombatTool(o) and not H.isFruitAbility(o) and not seen[o.Name] then
                    seen[o.Name]=true; table.insert(tools,o.Name)
                end
            end
            table.sort(tools)
            local i=table.find(tools,c.weapon) or 0
            c.weapon=tools[i%#tools+1]
            U.weapon.Text="Weapon: "..c.weapon
        end)
        line("fruitWeapon","Fruit ability: --",green,35)
        U.hoverHeight=wide("Farm hover: "..c.bossHoverHeight.." studs",function()
            local i=table.find(c.bossHoverHeights,c.bossHoverHeight) or 1
            c.bossHoverHeight=c.bossHoverHeights[i%#c.bossHoverHeights+1]
            U.hoverHeight.Text="Farm hover: "..c.bossHoverHeight.." studs"
        end)
        line("boss","Quest farm inactive",nil,35); line("bossScan","Alive: scanning",nil,60); line("fallback","Quest: standby",nil,35); line("bossHP","Boss HP: --"); line("attackMode","M1: idle",nil,35); line("hover","Hover: idle",nil,35); line("playerHP","Player HP: --"); line("bossSafety","Combat safety: enabled",green,35)
        heading("STATISTICS",purple); line("movement","Inactive"); line("worker","Worker: starting",nil,35); line("healthStatus","Session: starting",nil,35); line("stats",""); line("route",""); line("memory","")
    end
    local function listRow(text,i)
        local l=label(U.list,text,UDim2.new(1,-8,0,58),UDim2.fromOffset(0,0),white)
        l.LayoutOrder=i
        return l
    end
    function H.ensureUI()
        if not s.running then return false end
        local pg=H.player:FindFirstChildOfClass("PlayerGui")
        if not pg then return false end
        H.pg=pg
        if U.gui and U.gui.Parent==pg and not s.guiLost then
            return true
        end
        local other=pg:FindFirstChild("SecondSeaHub")
        if other and other~=U.gui then
            H.shutdown("Replaced by another Hub instance")
            return false
        end
        local now=os.clock()
        if now<(s.nextUiRecovery or 0) then return false end
        s.nextUiRecovery=now+10
        s.uiRecoveries=s.uiRecoveries or 0
        if U.gui and U.gui.Parent then
            -- Remove only our obsolete GUI, not another instance.
            U.gui:Destroy()
        end
        for o in pairs(s.markers) do H.removeMarker(o) end
        H.buildUI(true)
        s.guiLost=false
        s.uiRecoveries+=1
        H.pruneConnections()
        H.log("Hub UI restored #"..s.uiRecoveries.." | Mode: "..s.mode)
        return true
    end
    function H.updateUI()
        if not H.ensureUI() then return end
        local now,f,g=os.clock(),s.factory,s.gacha
        for k,x in pairs(buttons) do
            local on=x.mode and s.mode==k or (not x.mode and c[k])
            x.o.Text=x.title..(on and ": ON" or ": OFF")
            x.o.BackgroundColor3=on and Color3.fromRGB(35,85,55) or Color3.fromRGB(42,40,58)
        end
        U.speed.Text="Speed: "..c.speed; U.weapon.Text="Weapon: "..c.weapon; U.interval.Text="Spawn interval: "..(c.fruitInterval / 60) .. " min"
        local activeFruit
        for o in pairs(H.inventory()) do
            if H.isFruitAbility(o) and (not activeFruit or o.Name<activeFruit.Name) then activeFruit=o end
        end
        local mastery=activeFruit and (activeFruit:FindFirstChild("Level") or activeFruit:FindFirstChild("Mastery"))
        U.fruitWeapon.Text=activeFruit and ("Fruit ability: "..activeFruit.Name..(mastery and mastery:IsA("ValueBase") and (" | Mastery: "..tostring(mastery.Value)) or "")) or "Fruit ability: not detected"
        local connected=H.world.DistributedGameTime
        U.session.Text="Connected: "..H.fmt(connected); U.server.Text="Server age: at least "..H.fmt(connected)
        local age=math.floor(now-(s.workerLastStep or now))
        U.worker.Text="Worker: "..(s.workerJob or "Ready").." | Step: "..age.."s | Window: "..(s.windowFocused==false and "background" or "active")
        U.healthStatus.Text="Runtime: "..H.fmt(now-(s.startedAt or now)).." | UI restores: "..(s.uiRecoveries or 0).." | Connections: "..#s.connections
        U.priority.Text="Priority: "..(c.sea==3 and s.priority=="Factory" and "Castle Raid" or s.priority)
        local level=H.data("Level")
        U.farmLevel.Text="Your level: "..tostring(level or "Waiting for level")
        U.levelSource.Text=level and ("Source: "..tostring(s.levelSource or "--")) or "Source: not detected"
        local _,_,hum=H.char()
        U.playerHP.Text=hum and string.format("Player HP: %.0f / %.0f",hum.Health,hum.MaxHealth) or "Player HP: --"
        U.bossSafety.Text=s.boss.retreating and "Emergency retreat / HP recovery" or ("Combat safety: "..math.floor(c.bossRetreatHP*100).."% retreat / "..math.floor(c.bossResumeHP*100).."% resume")
        U.factoryTimer.Text=(c.sea==1 or c.sea==0) and "Factory / Castle Raid unavailable here" or f.active and (now<f.opens and "Opens in: "..H.fmt(f.opens-now) or "Raid estimate: "..H.fmt(f.deadline-now)) or (f.lastEnd and (c.sea==3 and "Next Castle Raid ~ " or "Next Factory ~ ")..H.fmt(c.factoryInterval-(now-f.lastEnd)) or (c.sea==3 and "Next Castle Raid: Unknown" or "Next Factory: Unknown"))
        U.fruitTimer.Text=s.lastFruit and "Next Fruit ~ "..H.fmt(c.fruitInterval-(now-s.lastFruit)) or "Next Fruit: Unknown"
        if s.lastFruit and now-s.lastFruit>=c.fruitInterval and not s.fruitAlerted then s.fruitAlerted=true; H.notify("Fruit timer","Expected spawn window") end
        U.balance.Text="Beli: "..tostring(H.data("Beli") or "Unknown"); U.price.Text="Estimated price: "..tostring(H.price() or "Unknown")
        U.lastFruit.Text="Last fruit: "..g.lastFruit.." | Bought: "..s.counts.gacha
        if not c.gacha then U.gachaTimer.Text="Auto Buy Disabled"
        elseif g.nextAttempt>now and g.cooldownSource then
            U.gachaTimer.Text="Next Roll: "..H.fmt(g.nextAttempt-now).." ["..g.cooldownSource.."]"
        elseif g.busy then U.gachaTimer.Text="Gacha active"
        elseif g.nextAttempt>now then U.gachaTimer.Text="Next check: "..H.fmt(g.nextAttempt-now)
        elseif f.active or s.priority=="Fruit" then U.gachaTimer.Text="Ready | higher priority active"
        else U.gachaTimer.Text="Ready to roll" end
        U.stats.Text=string.format("Chests: %d | Bosses: %d | Cores: %d",s.counts.chests,s.counts.bosses,s.counts.cores)
        U.route.Text="Explored: "..s.explored.."/"..#s.route; U.memory.Text="Chest Memory: "..#s.memory
        local n=0
        for o,x in pairs(s.fruits) do
            n+=1; H.marker(o)
            local marker=s.markers[o]
            if marker and marker:FindFirstChild("Info") then local d=H.distance(o); marker.Info.Text=x.name.."\n"..(d==math.huge and "Unknown" or math.floor(d).." studs") end
        end
        U.storeStats.Text="Stored: "..s.counts.stored.." | Dropped: "..s.counts.dropped
        local marked=0
        for _,marker in pairs(s.markers) do if marker.Parent and marker.Adornee and marker.Enabled then marked+=1 end end
        U.espStatus.Text=not c.esp and "ESP: OFF" or ("ESP: ON | Markers: "..marked.." | "..(s.fruitScanAt and ("Scan "..math.floor(now-s.fruitScanAt).."s ago | Errors: "..(s.fruitScanErrors or 0)) or "Waiting for first scan"))
        U.fruitCount.Text="Detected: "..n.." | Collected: "..s.counts.collected.." | Total: "..s.counts.fruits
        if s.minimized then return end
        local scroll=U.list.CanvasPosition
        local entries={}
        if s.view=="History" then
            for _,x in ipairs(s.history) do table.insert(entries,x) end
        elseif s.view=="Chest Memory" then
            for _,x in ipairs(s.memory) do
                table.insert(entries,x.kind.." | "..H.fmt(x.expires-now)..string.format("\n%.0f, %.0f, %.0f",x.pos.X,x.pos.Y,x.pos.Z))
            end
        else
            for o,x in pairs(s.fruits) do
                local p=H.pos(o); local d=H.distance(o)
                table.insert(entries,x.name.." | "..(d==math.huge and "Unknown" or math.floor(d).." studs")..(p and string.format("\n%.0f, %.0f, %.0f",p.X,p.Y,p.Z) or "").." | "..H.fmt(now-x.found))
            end
            table.sort(entries)
        end
        if #entries==0 then entries[1]="No entries" end
        U.rows=U.rows or {}
        for i,value in ipairs(entries) do
            local l=U.rows[i]
            if not l or not l.Parent then
                l=listRow(value,i); U.rows[i]=l
            elseif l.Text~=value then l.Text=value end
            l.Visible=true
        end
        for i=#entries+1,#U.rows do U.rows[i].Visible=false end
        U.list.CanvasPosition=scroll
    end
end
