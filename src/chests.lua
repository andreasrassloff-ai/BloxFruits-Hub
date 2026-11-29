return function(H)
    local s,c=H.state,H.config
    local function chestName(o)
        local n=H.norm(o.Name)
        if n:find("spawn") or n:find("template") or n:find("effect") then return false end
        return n:match("^chest%d*$") or n:match("^%a+chest%d*$") or n:match("^chest%a+%d*$")
    end
    local function kind(o)
        local n=H.norm(o.Name)
        if n:find("diamond") or n=="chest3" then return "Diamond" end
        if n:find("gold") or n=="chest2" then return "Gold" end
        if n:find("silver") or n=="chest1" then return "Silver" end
        return "Unknown"
    end
    local function isChest(o)
        if (not o:IsA("Model") and not o:IsA("BasePart")) or not chestName(o) or H.insideCharacter(o) or not H.pos(o) then return false end
        local p=o.Parent
        while p and p~=H.world do
            if p:IsA("Model") and chestName(p) then return false end
            p=p.Parent
        end
        return true
    end
    local function memoryHas(list,o,p)
        for _,x in ipairs(list) do if x.expires>os.clock() and (x.obj==o or (x.pos-p).Magnitude<=6) then return true end end
        return false
    end
    local function save(list,o,p,k,ttl)
        if not memoryHas(list,o,p) then table.insert(list,{obj=o,pos=p,kind=k,expires=os.clock()+ttl}); return true end
        return false
    end
    function H.clean()
        for _,list in ipairs({s.memory,s.retries,s.fruitSeen}) do
            for i=#list,1,-1 do if list[i].expires<=os.clock() then table.remove(list,i) end end
        end
        for o,t in pairs(s.fruitRetries) do if t<=os.clock() or not o:IsDescendantOf(H.world) then s.fruitRetries[o]=nil end end
    end
    function H.scan()
        if s.scanBusy or not s.running then return end
        s.scanBusy=true
        local ok,err=pcall(function()
            local found={}
            local scanned,errors=0,0
            local scanChests=s.mode=="Chest" or s.mode=="Explore"
            local objects=H.world:GetDescendants()
            for i,o in ipairs(objects) do
                if not s.running then return end
                if o.Parent then
                    if o:IsA("Tool") or o:IsA("Model") then
                        scanned+=1
                        local registered,err=pcall(H.registerFruit,o)
                        if not registered then
                            errors+=1
                            if errors<=3 then warn("[Fruit scan]",o.Name,err) end
                        end
                    end
                    if scanChests and isChest(o) then table.insert(found,o) end
                end
                if i%250==0 then task.wait() end
            end
            if not s.running then return end
            if scanChests then s.chests=found end
            for o in pairs(s.fruits) do if not H.isFruit(o) then s.fruits[o]=nil; H.removeMarker(o) end end
            s.scanned=true; s.fruitScanAt=os.clock(); s.fruitScanObjects=scanned; s.fruitScanErrors=errors
        end)
        s.scanBusy=false
        if not ok then error(err) end
    end
    function H.bestChest()
        local _,r=H.char()
        if not r then return end
        local best,p,m,k,rank,d=nil,nil,nil,nil,-1,math.huge
        for _,o in ipairs(s.chests) do
            if o:IsDescendantOf(H.world) then
                local pos,mem=H.pos(o),H.stable(o)
                if pos and mem and not memoryHas(s.memory,o,mem) and not memoryHas(s.retries,o,mem) then
                    local typ=kind(o)
                    local q=c.highValue and c.chestTypes[typ].rank or 0
                    local dist=(r.Position-pos).Magnitude
                    if q>rank or (q==rank and dist<d) then best,p,m,k,rank,d=o,pos,mem,typ,q,dist end
                end
            end
        end
        return best,p,m,k,d
    end
    function H.generateRoute()
        s.route={}; s.routeIndex=1; s.explored=0
        local used={}
        local function add(p)
            local key=string.format("%d:%d:%d",math.floor(p.X/10),math.floor(p.Y/10),math.floor(p.Z/10))
            if not used[key] then used[key]=true; table.insert(s.route,p) end
        end
        local areas=c.sea==2 and c.bosses or c.fallbackMobs
        for _,b in ipairs(areas) do
            for _,p in ipairs({b.giver,b.spawn}) do
                for x=-2,2 do for z=-2,2 do add(Vector3.new(p.X+x*650,math.max(150,p.Y+35),p.Z+z*650)) end end
            end
        end
        for x=-12000,12000,1200 do
            local rev=math.floor((x+12000)/1200)%2==1
            for i=0,25 do add(Vector3.new(x,160,rev and 15000-i*1200 or -15000+i*1200)) end
        end
    end
    function H.exploreStep(v)
        if #s.route==0 then H.generateRoute() end
        if s.routeIndex>#s.route then s.routeIndex=1; s.explored=0 end
        if H.fly(s.route[s.routeIndex],v) then s.explored+=1; task.wait(1); if H.active(v) then H.scan() end end
        if H.active(v) then s.routeIndex+=1; s.lastExplore=os.clock() end
    end
    function H.chestStep(v)
        local o,p,m,k,d=H.bestChest()
        if c.fullMap and (not o or os.clock()-s.lastExplore>90) then H.exploreStep(v); return end
        if not o then H.status("movement","Searching chests"); return end
        H.status("movement",k.." chest | "..math.floor(d).." studs")
        local reached=H.fly(p+Vector3.new(0,2.5,0),v,o)
        task.wait(0.5)
        if not H.active(v) then return end
        local _,r=H.char()
        if reached or (r and (r.Position-p).Magnitude<=8) then
            if save(s.memory,o,m,k,c.chestTypes[k].cd) then s.counts.chests+=1; H.log(k.." chest visited") end
        else save(s.retries,o,m,k,60) end
    end
end
