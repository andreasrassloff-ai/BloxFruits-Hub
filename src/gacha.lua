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
    -- Parse only explicit cooldowns; do not interpret prices or arbitrary numbers as time.
    local function duration(text, trusted)
        if type(text)~="string" then return nil end
        local t=text:gsub("<[^>]*>"," "):lower()
        local context=t:find("cooldown",1,true) or t:find("wait",1,true)
            or t:find("come back",1,true) or t:find("try again",1,true)
            or t:find("remaining",1,true) or t:find("next roll",1,true)
            or t:find("warten",1,true) or t:find("verbleibend",1,true)
            or t:find("erneut",1,true) or t:find("zurück",1,true)
        if not trusted and not context then return nil end
        local h,m,sec=t:match("(%d+):(%d%d):(%d%d)")
        local n
        if h then
            h,m,sec=tonumber(h),tonumber(m),tonumber(sec)
            if m<60 and sec<60 then n=h*3600+m*60+sec end
        else
            local x,y=t:match("(%d+):(%d%d)")
            if x then
                x,y=tonumber(x),tonumber(y)
                if y<60 then
                    -- Zioles displays two-component cooldowns as hours:minutes.
                    n=x*3600+y*60
                end
            end
        end
        if not n then
            local total,matched=0,false
            for amount,unit in t:gmatch("(%d+)%s*([%a]+)") do
                local v=tonumber(amount)
                if unit=="h" or unit=="hr" or unit=="hrs" or unit=="hour" or unit=="hours" or unit=="std" or unit=="stunde" or unit=="stunden" then
                    total+=v*3600; matched=true
                elseif unit=="m" or unit=="min" or unit=="mins" or unit=="minute" or unit=="minutes" or unit=="minuten" then
                    total+=v*60; matched=true
                elseif unit=="s" or unit=="sec" or unit=="secs" or unit=="second" or unit=="seconds" or unit=="sek" or unit=="sekunde" or unit=="sekunden" then
                    total+=v; matched=true
                end
            end
            if matched then n=total end
        end
        if n and n>=0 and n<=c.gachaInterval then return math.max(1,math.ceil(n)) end
    end
    local function cooldownFromResponse(value,depth,seen,key)
        if depth>5 then return nil end
        local k=H.norm(key or "")
        local secondsKey=k=="cooldownremaining" or k=="remainingcooldown" or k=="remainingseconds"
            or k=="cooldownseconds" or k=="retryafter" or k=="retryafterseconds"
            or k=="secondsremaining"
        local msKey=k=="remainingmilliseconds" or k=="cooldownremainingms" or k=="retryafterms"
        local minuteKey=k=="remainingminutes" or k=="cooldownminutes" or k=="retryafterminutes"
        if type(value)=="number" then
            if msKey then value=value/1000 elseif minuteKey then value=value*60 end
            if (secondsKey or msKey or minuteKey) and value>=0 and value<=c.gachaInterval then
                print("[Gacha time field]",key,value,"seconds")
                return math.max(1,math.ceil(value))
            end
            if k=="nextrollat" or k=="nextpurchaseat" or k=="cooldownendsat" then
                if value>1e12 then value=value/1000 end
                local remaining=value-os.time()
                if remaining>=0 and remaining<=c.gachaInterval then return math.max(1,math.ceil(remaining)) end
            end
        elseif type(value)=="string" then
            if secondsKey or msKey or minuteKey then
                local number=tonumber(value)
                if number then return cooldownFromResponse(number,depth+1,seen,key) end
            end
            return duration(value,secondsKey or msKey or minuteKey or k=="cooldown" or k=="remainingtime" or k=="timeremaining")
        elseif type(value)=="table" and not seen[value] then
            seen[value]=true
            local best
            for field,entry in pairs(value) do
                local n=cooldownFromResponse(entry,depth+1,seen,tostring(field))
                if n and (not best or n>best) then best=n end
            end
            return best
        end
    end
    local function hudText()
        local out={}
        for _,o in ipairs(H.pg:GetDescendants()) do
            if (o:IsA("TextLabel") or o:IsA("TextButton")) and not o:IsDescendantOf(H.ui.gui) then
                local p=o
                local visible=true
                while p and p~=H.pg do
                    if (p:IsA("GuiObject") and not p.Visible) or (p:IsA("ScreenGui") and not p.Enabled) then visible=false; break end
                    p=p.Parent
                end
                if visible then out[o]=o.Text end
            end
        end
        return out
    end
    local function hudCooldown(before)
        local best,raw
        for o,t in pairs(hudText()) do
            if before[o]~=t then
                local lower=t:lower()
                local path=o:GetFullName():lower()
                local related=path:find("gacha",1,true) or path:find("zioles",1,true)
                    or lower:find("gacha",1,true) or lower:find("zioles",1,true)
                local n=duration(t,related~=nil)
                if n and (not best or n>best) then best=n; raw=t end
            end
        end
        return best,raw
    end
    local function syncCooldown(n,source)
        g.nextAttempt=os.clock()+n+2
        g.cooldownSource=source
        H.status("gacha","Cooldown synchronized: "..H.fmt(n).." ("..source..")")
        H.log("Gacha cooldown: "..H.fmt(n).." ["..source.."]")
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
        local beforeHUD=hudText()
        g.cooldownSource=nil
        g.nextAttempt=os.clock()+600
        H.status("gacha","Requesting purchase")
        local response=table.pack(request())
        local ok,result=response[1],response[2]
        print("[Gacha response]",table.unpack(response,1,response.n))
        local serverRemaining=cooldownFromResponse(response,0,{})
        local hudRemaining,hudRaw
        local item,name
        for _=1,16 do
            if not s.running then return end
            task.wait(0.5)
            item,name=H.newFruit(before)
            local n,raw=hudCooldown(beforeHUD)
            if n and (not hudRemaining or n>hudRemaining) then hudRemaining=n; hudRaw=raw end
            if item then break end
        end
        local remaining=hudRemaining or serverRemaining
        local source=hudRemaining and "Game HUD" or (serverRemaining and "Server" or nil)
        if hudRaw then print("[Gacha raw HUD]",hudRaw) end
        print("[Gacha parsed seconds] HUD:",hudRemaining,"Server:",serverRemaining,"Selected:",remaining)
        local after=H.data("Beli")
        local spent=after and after<money
        if item and spent then s.counts.gacha+=1; H.notify("Random fruit",name) end
        if item or spent then
            g.lastFruit=name or "Check inventory"; g.lastPurchase=os.clock(); g.nextAttempt=g.lastPurchase+c.gachaInterval
            g.cooldownSource="Purchase estimate"
            H.status("gacha",item and spent and "Purchased: "..name or "Possible purchase; check inventory")
        elseif remaining then
            syncCooldown(remaining,source)
        else
            H.status("gacha",ok and "Cooldown unknown; retry in 10 min" or "Purchase failed: "..tostring(result))
            warn("[Gacha] No readable cooldown; retry after 10 minutes")
        end
    end
    function H.gachaStep(v)
        if g.busy or not c.gacha or not H.active(v) then return end
        g.busy=true
        local ok,err=pcall(function()
            if travel(v) then buy(v) elseif H.active(v) then g.nextAttempt=os.clock()+600; g.cooldownSource=nil end
        end)
        g.busy=false
        if not ok then g.nextAttempt=os.clock()+600; g.cooldownSource=nil; H.status("gacha","Error: "..tostring(err)); warn("[Gacha]",err) end
    end
end
