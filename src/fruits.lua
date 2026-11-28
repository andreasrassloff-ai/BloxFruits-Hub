return function(H)
    local s,c=H.state,H.config
    local names={}
    for _,n in ipairs({"Rocket","Spin","Blade","Chop","Spring","Bomb","Smoke","Spike","Flame","Eagle","Falcon","Ice","Sand","Dark","Diamond","Light","Rubber","Barrier","Creation","Ghost","Revive","Magma","Quake","Buddha","Love","Spider","String","Sound","Phoenix","Portal","Door","Rumble","Lightning","Pain","Paw","Blizzard","Gravity","Mammoth","T-Rex","Dough","Shadow","Venom","Control","Spirit","Soul","Gas","Leopard","Tiger","Yeti","Kitsune","Dragon","Dragon East","Dragon West","East Dragon","West Dragon","Magnet","Kilo"}) do names[H.norm(n)]=true end
    local function known(n)
        local x=H.norm(n)
        if x=="fruit" or names[x] or names[x:gsub("fruit$",""):gsub("^fruit","")] then return true end
        local a,b=tostring(n):match("^(.+)%-(.+)$")
        return a and b and H.norm(a)==H.norm(b) and names[H.norm(a)] or false
    end
    function H.fruitName(o)
        local a=o:GetAttribute("OriginalName")
        return (a and known(a)) or known(o.Name) or (o:IsA("Tool") and o.ToolTip:lower():find("blox fruit",1,true)) or false
    end
    function H.fruitDisplay(o) return tostring(o:GetAttribute("OriginalName") or o.Name) end
    function H.isFruit(o)
        if not o:IsDescendantOf(H.world) or (not o:IsA("Tool") and not o:IsA("Model")) or H.insideCharacter(o) or not H.fruitName(o) then return false end
        if o:IsA("Model") and (o:FindFirstChildOfClass("Humanoid") or not o:FindFirstChild("Handle",true)) then return false end
        local p=o.Parent
        while p and p~=H.world do
            if p:IsA("Model") and H.fruitName(p) then return false end
            p=p.Parent
        end
        return H.part(o)~=nil
    end
    function H.newFruit(before)
        for o in pairs(H.inventory()) do if not before[o] and H.fruitName(o) then return o,H.fruitDisplay(o) end end
    end
    function H.removeMarker(o)
        if s.markers[o] then s.markers[o]:Destroy(); s.markers[o]=nil end
    end
    function H.marker(o)
        if not c.esp or s.markers[o] or not H.ui then return end
        local p=H.part(o)
        if not p then return end
        local g=Instance.new("BillboardGui")
        g.Adornee=p; g.AlwaysOnTop=true; g.Size=UDim2.fromOffset(220,65); g.StudsOffset=Vector3.new(0,4,0); g.MaxDistance=30000
        local t=Instance.new("TextLabel")
        t.Name="Info"; t.Size=UDim2.fromScale(1,1); t.BackgroundTransparency=1; t.TextColor3=Color3.fromRGB(125,255,170); t.TextStrokeTransparency=0.2; t.TextSize=16; t.TextWrapped=true; t.Text=H.fruitDisplay(o); t.Parent=g
        g.Parent=H.ui.gui; s.markers[o]=g
    end
    function H.registerFruit(o)
        if not s.running or not H.isFruit(o) or s.fruits[o] then return end
        local p=H.pos(o)
        if not p then return end
        local now,n=os.clock(),H.fruitDisplay(o)
        s.fruits[o]={name=n,found=now}; H.marker(o)
        for _,x in ipairs(s.fruitSeen) do
            if x.expires>now and x.name==H.norm(n) and (x.pos-p).Magnitude<=8 then return end
        end
        table.insert(s.fruitSeen,{name=H.norm(n),pos=p,expires=now+1200})
        s.counts.fruits+=1; H.notify("Fruit detected",n)
        if s.scanned and (not s.lastFruit or now-s.lastFruit>=c.fruitInterval-120) then s.lastFruit=now; s.fruitAlerted=false end
    end
    function H.startFruit()
        local pending={}
        H.connect(H.world.DescendantAdded,function(o)
            if not s.running then return end
            local p=o
            for _=1,6 do
                if not p or p==H.world then break end
                if (p:IsA("Tool") or p:IsA("Model")) and H.fruitName(p) then
                    pending[p]=os.clock()+0.3
                end
                p=p.Parent
            end
        end)
        task.spawn(function()
            while s.running do
                local now=os.clock()
                local processed=0
                for o,due in pairs(pending) do
                    if due<=now then
                        pending[o]=nil
                        if o.Parent then
                            local ok,err=pcall(H.registerFruit,o)
                            if not ok then warn("[Fruit event]",err) end
                        end
                        processed+=1
                        if processed>=50 then break end
                    end
                end
                task.wait(0.3)
            end
            table.clear(pending)
        end)
    end
    function H.nearestFruit()
        if not c.collect then return end
        local best,d=nil,math.huge
        for o in pairs(s.fruits) do
            if H.isFruit(o) and (s.fruitRetries[o] or 0)<=os.clock() then
                local x=H.distance(o)
                if x<d then best,d=o,x end
            end
        end
        return best,d
    end
    function H.collectStep(v)
        local o,d=H.nearestFruit()
        if not o then return end
        local p=H.pos(o)
        if not p then return end
        local name,before=H.fruitDisplay(o),H.inventory()
        H.status("collect","Flying to "..name.." | "..math.floor(d).." studs")
        H.fly(p+Vector3.new(0,1,0),v,o)
        for _=1,5 do
            if H.owned(o) or not H.active(v) or not o:IsDescendantOf(H.world) then break end
            local _,r=H.char()
            local part=H.part(o)
            if not r or not part or (r.Position-part.Position).Magnitude>10 then break end
            r.CFrame=CFrame.new(part.Position)*r.CFrame.Rotation
            task.wait(0.25)
            if H.active(v) and type(firetouchinterest)=="function" and not H.owned(o) and o:IsDescendantOf(H.world) then
                pcall(function() firetouchinterest(r,part,0); task.wait(0.1); firetouchinterest(r,part,1) end)
            end
            task.wait(0.45)
        end
        local item,newName=H.newFruit(before)
        if H.owned(o) or (item and H.norm(newName)==H.norm(name)) then
            s.counts.collected+=1; H.notify("Fruit collected",name); s.fruits[o]=nil; H.removeMarker(o)
            H.status("collect","Collected: "..name)
        elseif H.active(v) then
            s.fruitRetries[o]=os.clock()+30; H.status("collect","Pickup unconfirmed: "..name)
        end
    end
end
