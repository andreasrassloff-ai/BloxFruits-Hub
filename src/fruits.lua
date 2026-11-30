return function(H)
    local s,c=H.state,H.config
    local names={}
    for _,n in ipairs({"Rocket","Spin","Blade","Chop","Spring","Bomb","Smoke","Spike","Flame","Eagle","Falcon","Ice","Sand","Dark","Diamond","Light","Rubber","Barrier","Creation","Ghost","Revive","Magma","Quake","Buddha","Love","Spider","String","Sound","Phoenix","Portal","Door","Rumble","Lightning","Pain","Paw","Blizzard","Gravity","Mammoth","T-Rex","Dough","Shadow","Venom","Control","Spirit","Soul","Gas","Leopard","Tiger","Yeti","Kitsune","Dragon","Dragon East","Dragon West","East Dragon","West Dragon","Magnet","Kilo"}) do names[H.norm(n)]=true end
    local function known(n)
        local x=H.norm(n):gsub("%b[]",""):gsub("%b()","")
        if x=="fruit" or names[x] or names[x:gsub("fruit$",""):gsub("^fruit","")] then return true end
        local a,b=tostring(n):match("^(.+)%-(.+)$")
        return a and b and H.norm(a)==H.norm(b) and names[H.norm(a)] or false
    end
    function H.fruitName(o)
        local a=o:GetAttribute("OriginalName")
        if (a and known(a)) or known(o.Name) then return true end
        for _,key in ipairs({"FruitName","FruitType","FruitId"}) do
            local value=o:GetAttribute(key)
            if type(value)=="string" and known(value) then return true end
        end
        return o:IsA("Tool") and o.ToolTip:lower():find("blox fruit",1,true)~=nil or false
    end
    function H.fruitDisplay(o)
        return tostring(o:GetAttribute("OriginalName") or o:GetAttribute("FruitName") or o.Name)
    end
    function H.isFruit(o)
        if not o:IsDescendantOf(H.world) or (not o:IsA("Tool") and not o:IsA("Model")) or H.insideCharacter(o) or not H.fruitName(o) then return false end
        if o:IsA("Model") then
            if o:FindFirstChildOfClass("Humanoid") then return false end
            local handle=o:FindFirstChild("Handle",true)
            local identity=o:GetAttribute("OriginalName") or o:GetAttribute("FruitName") or o:GetAttribute("FruitType")
            -- Allow handle-less models only when they carry a recognized fruit identity.
            if not handle and not (type(identity)=="string" and known(identity)) then return false end
        end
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
    local storeRetry=setmetatable({},{__mode="k"})
    local dropped=setmetatable({},{__mode="k"})
    local dropSpots={}
    local function physical(o)
        if not o:IsA("Tool") or not H.owned(o) or not H.fruitName(o) then return false end
        -- Physical fruits have a fruit item name and a server storage identifier.
        -- Never treat an equipped ability such as Control-Control as an item.
        local orig=o:GetAttribute("OriginalName")
        local name=o.Name:lower()
        return type(orig)=="string" and orig~="" and name:match("fruit%s*$")~=nil
            and o:FindFirstChild("Handle")~=nil
    end
    -- A fruit ability is not a physical fruit item. Require positive ability
    -- evidence and reject pickup/storage item naming before combat selection.
    function H.isFruitAbility(o)
        if not o or not o:IsA("Tool") or not H.owned(o) then return false end
        local raw=o.Name
        local n=H.norm(raw)
        if n=="fruit" or n:match("fruit$") or n:match("^fruit") or physical(o) then return false end
        local handle=o:FindFirstChild("Handle")
        local original=o:GetAttribute("OriginalName")
        local a,b=raw:match("^(.+)%-(.+)$")
        local abilityName=a and b and H.norm(a)==H.norm(b) and names[H.norm(a)]
        local tip=H.norm(o.ToolTip)
        local data=H.player:FindFirstChild("Data")
        local active=data and (data:FindFirstChild("DevilFruit") or data:FindFirstChild("BloxFruit"))
        local activeName=active and active:IsA("StringValue") and H.norm(active.Value) or ""
        local matchesActive=activeName~="" and (n==activeName or activeName==n..n)
        -- A physical tool with a Handle and storage identity is ambiguous:
        -- do not activate it unless it has the explicit ability name and mastery.
        local mastery=o:FindFirstChild("Level") or o:FindFirstChild("Mastery")
        if handle and original and not (abilityName and mastery) then return false end
        return (abilityName and (not handle or mastery~=nil))
            or ((tip=="bloxfruit" or matchesActive) and H.fruitName(o) and (not handle or mastery~=nil))
            or false
    end
    function H.newPhysicalFruit(before)
        for o in pairs(H.inventory()) do
            if not before[o] and o:IsA("Tool") and H.fruitName(o) and not H.isFruitAbility(o) then
                local handle=o:FindFirstChild("Handle")
                local n=H.norm(o.Name)
                local identity=o:GetAttribute("OriginalName") or o:GetAttribute("FruitName") or o:GetAttribute("FruitType")
                if handle and (physical(o) or n:match("fruit$") or (type(identity)=="string" and known(identity))) then
                    return o,H.fruitDisplay(o)
                end
            end
        end
    end
    function H.isCombatTool(o)
        if not o or not o:IsA("Tool") or not H.owned(o) then return false end
        if H.isFruitAbility(o) then return true end
        return not H.fruitName(o)
    end
    function H.resolveCombatTool()
        local ch=H.player.Character
        local bag=H.player:FindFirstChild("Backpack")
        local function find(root)
            if not root then return end
            if c.weapon~="Equipped Fruit" then
                local tool=root:FindFirstChild(c.weapon)
                if H.isCombatTool(tool) then return tool end
                return
            end
            local selected
            for _,tool in ipairs(root:GetChildren()) do
                if H.isFruitAbility(tool) and (not selected or tool.Name<selected.Name) then selected=tool end
            end
            return selected
        end
        return find(ch) or find(bag)
    end
    function H.storeReady()
        if not c.autoStore then return false end
        if s.storeBusy then return true end
        for o in pairs(H.inventory()) do
            if physical(o) and (storeRetry[o] or 0)<=os.clock() then return true end
        end
        return false
    end
    local function visible(o)
        local p=o
        while p and p~=H.pg do
            if (p:IsA("GuiObject") and not p.Visible) or (p:IsA("ScreenGui") and not p.Enabled) then return false end
            p=p.Parent
        end
        return p==H.pg
    end
    local function hud()
        local out={}
        for _,o in ipairs(H.pg:GetDescendants()) do
            if (o:IsA("TextLabel") or o:IsA("TextButton")) and not o:IsDescendantOf(H.ui.gui) and visible(o) then
                out[o]=o.Text
            end
        end
        return out
    end
    local function capacity(t)
        if type(t)~="string" then return false end
        t=t:lower():gsub("<[^>]*>"," "):gsub("’","'")
        local fruit=t:find("fruit",1,true) or t:find("frucht",1,true)
        local storage=t:find("stor",1,true) or t:find("lager",1,true)
        local limit=t:find("maximum",1,true) or t:find("capacity",1,true) or t:find("limit",1,true)
            or t:find("full",1,true) or t:find("already have",1,true) or t:find("already own",1,true) or t:find("any more",1,true)
            or t:find("anymore",1,true) or t:find("no more",1,true) or t:find("cannot store another",1,true) or t:find("can't store another",1,true)
            or t:find("only store",1,true) or t:find("nicht mehr",1,true) or t:find("bereits vorhanden",1,true) or t:find("voll",1,true)
        return fruit~=nil and storage~=nil and limit~=nil
    end
    local function capacityResponse(value,depth,seen)
        if type(value)=="string" then return capacity(value) and value or nil end
        if type(value)~="table" or depth>4 or seen[value] then return end
        seen[value]=true
        for _,v in pairs(value) do
            local text=capacityResponse(v,depth+1,seen)
            if text then return text end
        end
    end
    local function capacityHUD(before)
        for o,t in pairs(hud()) do
            if before[o]~=t and capacity(t) then return t end
        end
    end
    local function exactDropButton()
        -- Require the actual fruit action menu: Drop, Eat and Store in the same GUI subtree.
        for o,t in pairs(hud()) do
            local clean=t:lower():gsub("<[^>]*>",""):gsub("^%s+",""):gsub("%s+$","")
            if clean=="drop" or clean=="fallen lassen" then
                local btn=o:IsA("GuiButton") and o or o:FindFirstAncestorWhichIsA("GuiButton")
                if btn and visible(btn) then
                    local parent=btn.Parent
                    for _=1,3 do
                        if not parent or parent:IsA("ScreenGui") then break end
                        local eat,store=false,false
                        for _,x in ipairs(parent:GetDescendants()) do
                            if (x:IsA("TextLabel") or x:IsA("TextButton")) and visible(x) then
                                local label=x.Text:lower():gsub("<[^>]*>",""):gsub("^%s+",""):gsub("%s+$","")
                                eat=eat or label=="eat" or label=="essen"
                                store=store or label=="store" or label=="lagern" or label=="einlagern"
                            end
                        end
                        if eat and store then return btn end
                        parent=parent.Parent
                    end
                end
            end
        end
    end
    local function dropFruit(o,v)
        if not H.active(v) or not c.dropFull or not physical(o) then return false end
        local ch,r,h=H.char()
        if not ch or not r or not h or h.Health<=0 then return false end
        local oldTool=ch:FindFirstChildOfClass("Tool")
        local original=o:GetAttribute("OriginalName")
        local position=r.Position
        if o.Parent~=ch then h:EquipTool(o); task.wait(0.25) end
        if o.Parent~=ch or not H.active(v) then return false end
        -- Opening a physical fruit's action menu does not select Eat.
        o:Activate()
        local button
        for _=1,12 do
            if not H.active(v) or not physical(o) or o.Parent~=ch then break end
            button=exactDropButton()
            if button then break end
            task.wait(0.2)
        end
        local clicked=false
        if button and H.active(v) and o.Parent==ch and visible(button) then
            dropped[o]=true
            table.insert(dropSpots,{name=H.norm(original),pos=position,expires=os.clock()+180})
            local p=button.AbsolutePosition+button.AbsoluteSize/2
            clicked=pcall(function()
                local input=game:GetService("VirtualInputManager")
                input:SendMouseButtonEvent(math.floor(p.X),math.floor(p.Y),0,true,game,0)
                task.wait(0.08)
                input:SendMouseButtonEvent(math.floor(p.X),math.floor(p.Y),0,false,game,0)
            end)
            for _=1,10 do
                if not H.owned(o) then break end
                task.wait(0.2)
            end
        end
        if oldTool and oldTool~=o and H.owned(oldTool) and h.Parent then
            pcall(function() h:EquipTool(oldTool) end)
        elseif H.owned(o) and h.Parent then pcall(function() h:UnequipTools() end) end
        return clicked and not H.owned(o)
    end
    local function runStore(v)
        if not H.active(v) or not c.autoStore then return end
        local o
        for candidate in pairs(H.inventory()) do
            if physical(candidate) and (storeRetry[candidate] or 0)<=os.clock() then o=candidate; break end
        end
        if not o then return end
        storeRetry[o]=os.clock()+60
        local remote=H.remote()
        if not remote then H.status("store","Store remote unavailable"); return end
        local before=hud()
        local name=H.fruitDisplay(o)
        H.status("store","Storing: "..name)
        local reply=table.pack(pcall(function() return remote:InvokeServer("StoreFruit",o:GetAttribute("OriginalName"),o) end))
        local full=reply[1] and capacityResponse(reply,0,{}) or nil
        print("[Fruit store response]",table.unpack(reply,1,reply.n))
        for _=1,12 do
            if not H.active(v) then return end
            if not H.owned(o) then break end
            full=full or capacityHUD(before)
            if full then break end
            task.wait(0.25)
        end
        if not H.owned(o) then
            if reply[1] then
                s.counts.stored+=1; H.status("store","Store completed: "..name); H.log("Fruit left hands after store: "..name)
            end
            return
        end
        if full then
            H.log("Storage limit: "..full)
            if c.dropFull and H.active(v) then
                H.status("store","Storage full; dropping: "..name)
                if dropFruit(o,v) then
                    s.counts.dropped+=1; H.notify("Fruit dropped",name); H.status("store","Dropped: "..name)
                else H.status("store","Drop unconfirmed; keeping fruit"); storeRetry[o]=os.clock()+120 end
            else H.status("store","Storage full; keeping fruit") end
        else H.status("store","Store unconfirmed; keeping fruit"); warn("[Fruit store] No explicit storage-limit message") end
    end
    function H.storeStep(v)
        if s.storeBusy then return end
        s.storeBusy=true
        local ok,err=pcall(runStore,v)
        s.storeBusy=false
        if not ok then H.status("store","Store error; keeping fruit"); warn("[Fruit store]",err) end
    end
    local function ignoreDropped(o)
        if dropped[o] then return true end
        local p=H.pos(o)
        local n=H.norm(H.fruitDisplay(o))
        for i=#dropSpots,1,-1 do
            local x=dropSpots[i]
            if x.expires<=os.clock() then table.remove(dropSpots,i)
            elseif p and n==x.name and (p-x.pos).Magnitude<=25 then return true end
        end
        return false
    end
    function H.removeMarker(o)
        if s.markers[o] then s.markers[o]:Destroy(); s.markers[o]=nil end
    end
    function H.marker(o)
        if not c.esp or not H.ui or not H.ui.gui or not H.ui.gui.Parent then return end
        if not H.isFruit(o) then H.removeMarker(o); return end
        local p=H.part(o)
        if not p then H.removeMarker(o); return end
        local existing=s.markers[o]
        if existing and existing.Parent and existing.Adornee==p and existing:FindFirstChild("Info") then
            existing.Enabled=true
            return
        end
        H.removeMarker(o)
        local g=Instance.new("BillboardGui")
        g.Name="FruitESPMarker"; g.Adornee=p; g.AlwaysOnTop=true; g.Enabled=true
        g.Size=UDim2.fromOffset(220,65); g.StudsOffset=Vector3.new(0,4,0); g.MaxDistance=30000
        local t=Instance.new("TextLabel")
        t.Name="Info"; t.Size=UDim2.fromScale(1,1); t.BackgroundTransparency=1; t.TextColor3=Color3.fromRGB(125,255,170); t.TextStrokeTransparency=0.2; t.TextSize=16; t.TextWrapped=true; t.Text=H.fruitDisplay(o); t.Parent=g
        g.Parent=H.ui.gui; s.markers[o]=g
    end
    function H.registerFruit(o)
        if not s.running or not H.isFruit(o) or ignoreDropped(o) then return end
        if s.fruits[o] then H.marker(o); return end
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
        s.fruitListenerActive=true
        H.connect(H.world.DescendantAdded,function(o)
            if not s.running then return end
            local p=o
            for _=1,6 do
                if not p or p==H.world then break end
                if (p:IsA("Tool") or p:IsA("Model")) and H.fruitName(p) then
                    pending[p]=pending[p] or os.clock()+0.3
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
            if H.isFruit(o) and not ignoreDropped(o) and (s.fruitRetries[o] or 0)<=os.clock() then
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
