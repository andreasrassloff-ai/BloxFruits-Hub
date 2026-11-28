return function(H)
    local s,c=H.state,H.config
    function H.stop()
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
    function H.attack(obj,root,v)
        if not H.active(v) then return false end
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
