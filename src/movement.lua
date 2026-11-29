return function(H)
    local s,c=H.state,H.config
    -- Prevent accidental chair seating only while an automated job is active.
    local seatedState=Enum.HumanoidStateType.Seated
    function H.restoreSeat()
        local saved=s.seatGuard
        s.seatGuard=nil
        if saved and saved.h.Parent then
            pcall(function() saved.h:SetStateEnabled(seatedState,saved.enabled) end)
        end
    end
    function H.ensureUnseated()
        if not s.running or s.priority=="None" then
            H.restoreSeat()
            return
        end
        local _,r,h=H.char()
        if not h or h.Health<=0 then H.restoreSeat(); return end
        if not s.seatGuard or s.seatGuard.h~=h then
            H.restoreSeat()
            s.seatGuard={h=h,enabled=h:GetStateEnabled(seatedState)}
        end
        local wasSeated=h.Sit or h.SeatPart~=nil or h:GetState()==seatedState
        if h:GetStateEnabled(seatedState) then h:SetStateEnabled(seatedState,false) end
        if wasSeated then
            h.Sit=false
            h:ChangeState(Enum.HumanoidStateType.GettingUp)
            if r then r.AssemblyLinearVelocity=Vector3.zero; r.AssemblyAngularVelocity=Vector3.zero end
            local now=os.clock()
            if not s.lastSeatNotice or now-s.lastSeatNotice>3 then
                s.lastSeatNotice=now
                H.log("Anti-Seat: released character from seat")
            end
        end
    end
    function H.releaseBossPose()
        local pose=s.boss.pose
        if not pose then return end
        s.boss.pose=nil
        if pose.h.Parent then pose.h.AutoRotate=pose.autoRotate end
        if pose.r.Parent then
            local p=pose.r.Position
            local heading=pose.heading or Vector3.new(0,0,-1)
            pose.r.CFrame=CFrame.lookAt(p,p+heading)
            pose.r.AssemblyAngularVelocity=Vector3.zero
        end
    end
    function H.stop()
        H.releaseBossPose()
        local _,r,h=H.char()
        if r then r.AssemblyLinearVelocity=Vector3.zero; r.AssemblyAngularVelocity=Vector3.zero end
        if r and h then h:MoveTo(r.Position) end
    end
    function H.restoreClip()
        for p,old in pairs(s.collisions) do
            if p.Parent then pcall(function() p.CanCollide=old end) end
        end
        s.collisions={}
    end
    local function holdBossPose()
        local pose=s.boss.pose
        if not pose or not s.running or s.priority~=pose.mode or pose.epoch~=s.epoch or not pose.r.Parent or not pose.h.Parent or pose.h.Health<=0 then return end
        if not pose.target or not pose.target.Parent then return end
        if pose.h.MaxHealth<=0 or pose.h.Health/pose.h.MaxHealth<c.bossRetreatHP then return end
        local p=pose.r.Position
        pose.h.AutoRotate=false
        pose.r.AssemblyAngularVelocity=Vector3.zero
        pose.r.CFrame=CFrame.lookAt(p,p-Vector3.new(0,1,0),pose.heading or Vector3.new(0,0,-1))
    end
    function H.startMovement()
        local input=game:GetService("UserInputService")
        s.windowFocused=true
        H.connect(input.WindowFocused,function() s.windowFocused=true end)
        H.connect(input.WindowFocusReleased,function() s.windowFocused=false end)
        H.connect(H.run.PreSimulation,H.ensureUnseated)
        H.connect(H.player.CharacterRemoving,H.restoreSeat)
        H.connect(H.run.PreSimulation,holdBossPose)
        H.connect(H.run.Stepped,function()
            if not s.running or not c.noClip then return end
            local ch=H.player.Character
            if not ch then return end
            for _,p in ipairs(ch:GetDescendants()) do
                if p:IsA("BasePart") then
                    if s.collisions[p]==nil then s.collisions[p]=p.CanCollide end
                    p.CanCollide=false
                end
            end
        end)
        H.connect(H.player.CharacterRemoving,H.restoreClip)
    end
    function H.fly(target,v,obj)
        if c.sea==1 and H.active(v) then
            local _,root=H.char()
            if root then
                local inside=root.Position.X>50000
                local goingInside=target.X>50000
                if inside~=goingInside then
                    local now=os.clock()
                    if s.lastEntrance and now-s.lastEntrance<8 then return false end
                    s.lastEntrance=now
                    local remote=H.remote()
                    if not remote then return false end
                    local entrance=goingInside and Vector3.new(61163,11,1819) or Vector3.new(3864,6,-1926)
                    H.status("movement",goingInside and "Entering Underwater City" or "Leaving Underwater City")
                    local ok=H.questRequest(remote,"requestEntrance",entrance)
                    if not ok then return false end
                    for _=1,24 do
                        if not H.active(v) then return false end
                        local _,r=H.char()
                        if r and (r.Position.X>50000)==goingInside then break end
                        task.wait(0.25)
                    end
                    local _,r=H.char()
                    if not r or (r.Position.X>50000)~=goingInside then return false end
                end
            end
        end
        -- Cursed Ship is a separate streamed area. Use its regular entrance when crossing regions.
        local _,currentRoot=H.char()
        if c.sea==2 and currentRoot and H.active(v) then
            local inside=currentRoot.Position.Z>25000
            local goingInside=target.Z>25000
            if inside~=goingInside then
                local now=os.clock()
                if s.lastEntrance and now-s.lastEntrance<8 then return false end
                s.lastEntrance=now
                local remote=H.remote()
                if not remote then return false end
                local entrance=goingInside and Vector3.new(923,127,32853) or Vector3.new(-6509,89,-133)
                H.status("movement",goingInside and "Entering Cursed Ship" or "Leaving Cursed Ship")
                local ok=H.questRequest(remote,"requestEntrance",entrance)
                if not ok then return false end
                for _=1,24 do
                    if not H.active(v) then return false end
                    local _,root=H.char()
                    if root and (root.Position.Z>25000)==goingInside then break end
                    task.wait(0.25)
                end
                local _,root=H.char()
                if not root or (root.Position.Z>25000)~=goingInside then
                    H.status("movement","Ship entrance unconfirmed")
                    return false
                end
            end
        end
        H.ensureUnseated()
        local started,progress,best=os.clock(),os.clock(),math.huge
        local _,initial=H.char()
        while H.active(v) do
            if s.priority=="Level" and H.bossSafetyNeeded and H.bossSafetyNeeded() then H.updatePriority(); return false end
            local _,r,h=H.char()
            if not r or r~=initial or not h or h.Health<=0 then return false end
            H.ensureUnseated()
            if obj and not obj:IsDescendantOf(H.world) then return false end
            local delta=target-r.Position
            local d=delta.Magnitude
            if d<=1.5 then H.stop(); return true end
            if d<best-1 then best=d; progress=os.clock() end
            if os.clock()-progress>5 or os.clock()-started>240 then
                H.status("movement","Movement blocked or timed out"); return false
            end
            H.status("movement","Direct flight | "..math.floor(d).." studs")
            local dt=math.min(H.run.Heartbeat:Wait(),0.05)
            if not H.active(v) or not r.Parent then return false end
            delta=target-r.Position; d=delta.Magnitude
            if d<=1.5 then return true end
            r.AssemblyLinearVelocity=Vector3.zero; r.AssemblyAngularVelocity=Vector3.zero
            r.CFrame=CFrame.new(r.Position+delta.Unit*math.min(c.speed*dt,d))*r.CFrame.Rotation
        end
        return false
    end
    -- Attempt a normal M1 input through available client input methods.
    local function clickM1(tool,root,method)
        if method=="Tool" then
            return pcall(function()
                tool:Activate()
                task.delay(0.07,function() if tool.Parent then pcall(function() tool:Deactivate() end) end end)
            end)
        end
        if s.windowFocused==false then return false,"Roblox window unfocused" end
        local camera=H.world.CurrentCamera
        if not camera then return false,"No camera" end
        local p,onScreen=camera:WorldToViewportPoint(root.Position)
        local point=onScreen and p.Z>0 and Vector2.new(p.X,p.Y) or camera.ViewportSize/2
        local frame=H.ui and H.ui.frame
        if frame and frame.Parent and frame.Visible then
            local a,z=frame.AbsolutePosition,frame.AbsoluteSize
            if point.X>=a.X-48 and point.X<=a.X+z.X+48
                and point.Y>=a.Y-48 and point.Y<=a.Y+z.Y+48 then
                return false,"Combat click overlaps Hub"
            end
        end
        if method=="VirtualUser" then
            return pcall(function()
                local vu=game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton1(point,camera.CFrame)
            end)
        end
        return pcall(function()
            local vim=game:GetService("VirtualInputManager")
            vim:SendMouseButtonEvent(math.floor(point.X),math.floor(point.Y),0,true,game,0)
            task.delay(0.07,function()
                pcall(function() vim:SendMouseButtonEvent(math.floor(point.X),math.floor(point.Y),0,false,game,0) end)
            end)
        end)
    end
    local methods={"Tool","VirtualInputManager","VirtualUser"}
    local function equippedWeapon()
        local ch,_,h=H.char()
        if not ch or not h then return end
        local tool=H.resolveCombatTool()
        if not tool then return end
        if tool.Parent~=ch then h:EquipTool(tool) end
        if tool.Parent==ch and H.isCombatTool(tool) then return tool end
    end
    local function bossAttack(obj,root,v)
        local mode=s.priority
        local state=mode=="Factory" and s.factory or s.boss
        local statusKey=mode=="Factory" and "factoryAttack" or "attackMode"
        local hoverKey=mode=="Factory" and "factoryHover" or "hover"
        local _,r,h=H.char()
        local enemyHum=obj:FindFirstChildOfClass("Humanoid")
        if not r or not h or not enemyHum then return false end
        local a=state.attackState
        if not a or a.obj~=obj or a.weapon~=c.weapon then
            a={obj=obj,weapon=c.weapon,method=1,lastHP=enemyHum.Health,lastDamage=os.clock(),lastSwitch=os.clock(),nextClick=0,nextDiagnostic=0,clicks=0}
            state.attackState=a
            H.log(mode.." hover engaged: "..obj.Name)
        end
        local function safe()
            if not H.active(v) or s.priority~=mode or not r.Parent or not root.Parent
                or not obj:IsDescendantOf(H.world) or h.Health<=0 or enemyHum.Health<=0 then return false end
            if (mode=="Level" and H.bossSafetyNeeded()) or (mode=="Factory" and H.factorySafetyNeeded()) then H.updatePriority(); return false end
            return true
        end
        if not s.boss.pose or s.boss.pose.h~=h or s.boss.pose.epoch~=v or s.boss.pose.target~=root then
            H.releaseBossPose()
            s.boss.pose={h=h,r=r,autoRotate=h.AutoRotate,epoch=v,target=root,mode=mode}
        end
        h.AutoRotate=false
        local stopAt=os.clock()+1.5
        repeat
            if not safe() then return false end
            local dt=math.min(H.run.Heartbeat:Wait(),0.05)
            if not safe() then return false end
            local now=os.clock()
            local p=root.Position
            local desired=p+Vector3.new(0,c.bossHoverHeight,0)
            local errorVector=desired-r.Position
            local errorDistance=errorVector.Magnitude
            local observedPitch=math.deg(math.asin(math.clamp(-r.CFrame.LookVector.Y,-1,1)))
            local observedHeight=r.Position.Y-p.Y
            local observedHorizontal=Vector3.new(r.Position.X-p.X,0,r.Position.Z-p.Z).Magnitude
            -- Follow the moving target each frame, including during approach.
            local nextPos=desired
            if errorDistance>2 then
                nextPos=r.Position+errorVector.Unit*math.min(c.speed*dt,errorDistance)
            end
            local facing=root.CFrame.LookVector
            local flat=Vector3.new(facing.X,0,facing.Z)
            if flat.Magnitude<0.1 then flat=Vector3.new(0,0,-1) end
            r.AssemblyLinearVelocity=Vector3.zero
            r.AssemblyAngularVelocity=Vector3.zero
            local heading=flat.Unit
            s.boss.pose.heading=heading
            h.AutoRotate=false
            -- Face downward with the body horizontal; a horizontal up reference avoids a degenerate vertical lookAt.
            r.CFrame=CFrame.lookAt(nextPos,nextPos-Vector3.new(0,1,0),heading)
            if now>=a.nextDiagnostic then
                a.nextDiagnostic=now+2
                H.status(hoverKey,string.format("Height %.1f / %d | Pitch %.0f / 90",observedHeight,c.bossHoverHeight,observedPitch))
                print("[Combat hover]",mode,obj.Name,"target",c.bossHoverHeight,"actual",observedHeight,"horizontal",observedHorizontal,"pitch",observedPitch,"clicks",a.clicks)
            end
            if enemyHum.Health<a.lastHP then a.lastDamage=now end
            a.lastHP=enemyHum.Health
            if now>=a.nextClick and (r.Position-p).Magnitude<=c.bossHoverHeight+8 and safe() then
                a.nextClick=now+c.bossM1Interval
                local tool=equippedWeapon()
                if not tool then
                    H.status(statusKey,"Hover active | Weapon missing: "..c.weapon)
                else
                    if s.windowFocused==false then
                        a.method=1
                    elseif now-a.lastDamage>3 and now-a.lastSwitch>3 then
                        a.method=a.method%#methods+1
                        a.lastSwitch=now
                    end
                    local method=methods[a.method]
                    local ok,err=clickM1(tool,root,method)
                    if ok then a.clicks+=1 end
                    H.status(statusKey,"M1: "..tool.Name.." | "..method.." | Clicks: "..a.clicks..(now-a.lastDamage>8 and " | No damage observed" or ""))
                    if not ok then
                        warn("[Combat M1]",mode,method,err)
                        a.method=s.windowFocused==false and 1 or a.method%#methods+1
                        a.lastSwitch=now
                    end
                end
            elseif errorDistance>3 then
                H.status("movement","Approaching above boss | "..math.floor(errorDistance).." studs")
            end
        until os.clock()>=stopAt
        return true
    end
    function H.attack(obj,root,v)
        if not H.active(v) then return false end
        H.ensureUnseated()
        if s.priority=="Level" or s.priority=="Factory" then return bossAttack(obj,root,v) end
        local ch,r,h=H.char()
        if not r or not h or h.Health<=0 then return false end
        local tool=equippedWeapon()
        if not tool or not tool:IsA("Tool") then H.status("movement","Weapon missing: "..c.weapon); return false end
        local p=root.Position
        if (r.Position-p).Magnitude>7 then return H.fly(p+Vector3.new(0,0,4),v,obj) end
        local look=Vector3.new(p.X,r.Position.Y,p.Z)
        if (look-r.Position).Magnitude>0.1 then r.CFrame=CFrame.lookAt(r.Position,look) end
        if s.priority=="Level" and H.bossSafetyNeeded and H.bossSafetyNeeded() then H.updatePriority(); return false end
        if H.active(v) then tool:Activate() end
        return true
    end
end
