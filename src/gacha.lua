return function(H)
    local s,c=H.state,H.config
    local g=s.gacha
    local names={bloxfruitgacha=true,bloxfruitsgacha=true,zioles=true,bloxfruitdealercousin=true,bloxfruitsdealercousin=true,dealercousin=true,cousin=true}
    local function find()
        for _,o in ipairs(H.world:GetDescendants()) do
            if o:IsA("Model") and names[H.norm(o.Name)] then
                local p=H.pos(o)
                if p then return o,p end
            end
        end
    end
    local function travel(v)
        local o,p=find()
        if not o then
            H.status("gacha","Flying to cafe")
            if not H.fly(c.cafePos,v) then return false end
            for _=1,20 do
                if not H.active(v) then return false end
                o,p=find(); if o then break end
                task.wait(0.5)
            end
        end
        if not o then H.status("gacha","Zioles not found"); return false end
        local part=H.part(o)
        H.status("gacha","Flying to Zioles")
        if not H.fly(p+(part and part.CFrame.LookVector*4 or Vector3.new(0,0,4)),v,o) then return false end
        task.wait(0.5)
        local _,r=H.char()
        p=H.pos(o)
        if not H.active(v) or not r or not p or (r.Position-p).Magnitude>12 then return false end
        local look=Vector3.new(p.X,r.Position.Y,p.Z)
        if (look-r.Position).Magnitude>0.1 then r.CFrame=CFrame.lookAt(r.Position,look) end
        H.status("gacha","Arrived at Zioles")
        return true
    end
    local function request()
        local modules=H.rs:FindFirstChild("Modules")
        local net=modules and modules:FindFirstChild("Net")
        local rf=net and net:FindFirstChild("RF/GachaNetworkRF")
        if rf and rf:IsA("RemoteFunction") then
            return pcall(function() return rf:InvokeServer({Context="Purchase",BoxName="ZiolesGacha"}) end)
        end
        local r=H.remote()
        if r then return pcall(function() return r:InvokeServer("Cousin","Buy") end) end
        return false,"No gacha remote"
    end
    function H.gachaReady()
        if not c.gacha then return false end
        if g.busy then return true end
        if os.clock()<g.nextAttempt then return false end
        local money,price=H.data("Beli"),H.price()
        return money and price and money>=price+c.reserve or false
    end
    local function buy(v)
        if not H.active(v) or not c.gacha then return end
        local money,price=H.data("Beli"),H.price()
        if not money or not price or money<price+c.reserve then return end
        local before=H.inventory()
        g.nextAttempt=os.clock()+120
        H.status("gacha","Requesting purchase")
        local ok,result=request()
        print("[Gacha response]",ok,result)
        local item,name
        for _=1,16 do
            if not s.running then return end
            task.wait(0.5)
            item,name=H.newFruit(before)
            if item then break end
        end
        local after=H.data("Beli")
        local spent=after and after<money
        if item and spent then s.counts.gacha+=1; H.notify("Random fruit",name) end
        if item or spent then
            g.lastFruit=name or "Check inventory"; g.lastPurchase=os.clock(); g.nextAttempt=g.lastPurchase+c.gachaInterval
            H.status("gacha",item and spent and "Purchased: "..name or "Possible purchase; check inventory")
        else
            H.status("gacha",ok and "Purchase unconfirmed" or "Purchase failed: "..tostring(result))
        end
    end
    function H.gachaStep(v)
        if g.busy or not c.gacha or not H.active(v) then return end
        g.busy=true
        local ok,err=pcall(function()
            if travel(v) then buy(v) elseif H.active(v) then g.nextAttempt=os.clock()+120 end
        end)
        g.busy=false
        if not ok then g.nextAttempt=os.clock()+120; H.status("gacha","Error: "..tostring(err)); warn("[Gacha]",err) end
    end
end
