return function(H)
    local s,c=H.state,H.config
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
    function H.startMovement()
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
        local started,progress,best=os.clock(),os.clock(),math.huge
        local _,initial=H.char()
        while H.active(v) do
            if s.priority=="Boss" and H.bossSafetyNeeded and H.bossSafetyNeeded() then H.updatePriority(); return false end
            local _,r,h=H.char()
            if not r or r~=initial or not h or h.Health<=0 then return false end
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
                tool:Deactivate()
                tool:Activate()
            end)
        end
        local camera=H.world.CurrentCamera
        if not camera then return false,"No camera" end
        local p,onScreen=camera:WorldToViewportPoint(root.Position)
        local point=onScreen and p.Z>0 and Vector2.new(p.X,p.Y) or camera.ViewportSize/2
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
            vim:SendMouseButtonEvent(math.floor(point.X),math.floor(point.Y),0,false,game,0)
        end)
    end
    local methods={"Tool","VirtualUser","VirtualInputManager"}
    local function equippedWeapon()
        local ch,_,h=H.char()
        if not ch or not h then return end
        local tool=ch:FindFirstChild(c.weapon)
        if tool and tool:IsA("Tool") then return tool end
        local bag=H.player:FindFirstChild("Backpack")
        tool=bag and bag:FindFirstChild(c.weapon)
        if tool and tool:IsA("Tool") then
            h:EquipTool(tool)
            if tool.Parent==ch then return tool end
        end
    end
    local function bossAttack(obj,root,v)
        local _,r,h=H.char()
        local enemyHum=obj:FindFirstChildOfClass("Humanoid")
        if not r or not h or not enemyHum then return false end
        local a=s.boss.attackState
        if not a or a.obj~=obj then
            a={obj=obj,method=1,lastHP=enemyHum.Health,lastDamage=os.clock(),lastSwitch=os.clock(),nextClick=0,nextDiagnostic=0}
            s.boss.attackState=a
            H.log("Boss hover engaged: "..obj.Name)
        end
        local function safe()
            if not H.active(v) or s.priority~="Boss" or not r.Parent or not root.Parent
                or not obj:IsDescendantOf(H.world) or h.Health<=0 or enemyHum.Health<=0 then return false end
            if H.bossSafetyNeeded() then H.updatePriority(); return false end
            return true
        end
        if not s.boss.pose or s.boss.pose.h~=h then
            H.releaseBossPose()
            s.boss.pose={h=h,r=r,autoRotate=h.AutoRotate}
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
                H.status("hover","Face down | Target: "..c.bossHoverHeight.." | Actual: "..string.format("%.1f",observedHeight).." | XZ: "..string.format("%.1f",observedHorizontal))
                print("[Boss hover]",obj.Name,"target",c.bossHoverHeight,"actual",observedHeight,"horizontal",observedHorizontal)
            end
            if enemyHum.Health<a.lastHP then a.lastDamage=now end
            a.lastHP=enemyHum.Health
            if now>=a.nextClick and errorDistance<=3 and safe() then
                a.nextClick=now+c.bossM1Interval
                local tool=equippedWeapon()
                if not tool then
                    H.status("attackMode","Hover active | Weapon missing: "..c.weapon)
                else
                    if now-a.lastDamage>3 and now-a.lastSwitch>3 then
                        a.method=a.method%#methods+1
                        a.lastSwitch=now
                    end
                    local method=methods[a.method]
                    local ok,err=clickM1(tool,root,method)
                    H.status("attackMode","M1: "..method..(now-a.lastDamage>8 and " | No damage observed" or ""))
                    if not ok then
                        warn("[Boss M1]",method,err)
                        a.method=a.method%#methods+1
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
        if s.priority=="Boss" then return bossAttack(obj,root,v) end
        local ch,r,h=H.char()
        if not r or not h or h.Health<=0 then return false end
        local tool=ch:FindFirstChild(c.weapon)
        if not tool then
            local b=H.player:FindFirstChild("Backpack")
            tool=b and b:FindFirstChild(c.weapon)
            if tool and tool:IsA("Tool") then h:EquipTool(tool) end
        end
        if not tool or not tool:IsA("Tool") then H.status("movement","Weapon missing: "..c.weapon); return false end
        local p=root.Position
        if (r.Position-p).Magnitude>7 then return H.fly(p+Vector3.new(0,0,4),v,obj) end
        local look=Vector3.new(p.X,r.Position.Y,p.Z)
        if (look-r.Position).Magnitude>0.1 then r.CFrame=CFrame.lookAt(r.Position,look) end
        if s.priority=="Boss" and H.bossSafetyNeeded and H.bossSafetyNeeded() then H.updatePriority(); return false end
        if H.active(v) then tool:Activate() end
        return true
    end
end
