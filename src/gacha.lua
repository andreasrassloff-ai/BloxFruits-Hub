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
        return o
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
    local function visible(o)
        local p=o
        while p and p~=H.pg do
            if (p:IsA("GuiObject") and not p.Visible) or (p:IsA("ScreenGui") and not p.Enabled) then return false end
            p=p.Parent
        end
        return o:IsDescendantOf(H.pg)
    end
    local function pressButton(o)
        if not o or not visible(o) then return false end
        local pos=o.AbsolutePosition+o.AbsoluteSize/2
        local ok,err=pcall(function()
            local vim=game:GetService("VirtualInputManager")
            vim:SendMouseButtonEvent(math.floor(pos.X),math.floor(pos.Y),0,true,game,0)
            task.wait(0.08)
            vim:SendMouseButtonEvent(math.floor(pos.X),math.floor(pos.Y),0,false,game,0)
        end)
        if not ok then warn("[Gacha UI click]",err) end
        return ok
    end
    local function openNpc(npc,v)
        if not H.active(v) or not npc then return false end
        local _,r=H.char()
        local p=H.pos(npc)
        if not r or not p or (r.Position-p).Magnitude>12 then return false end
        for _,o in ipairs(npc:GetDescendants()) do
            if not H.active(v) then return false end
            if o:IsA("ProximityPrompt") and o.Enabled then
                local ok=pcall(function()
                    if type(fireproximityprompt)=="function" then fireproximityprompt(o)
                    else o:InputHoldBegin(); task.wait(o.HoldDuration+0.1); o:InputHoldEnd() end
                end)
                if ok then H.log("Gacha NPC prompt activated"); return true end
            elseif o:IsA("ClickDetector") and type(fireclickdetector)=="function" then
                if pcall(fireclickdetector,o) then H.log("Gacha NPC click activated"); return true end
            end
        end
        local camera=H.world.CurrentCamera
        if camera then
            local point,onScreen=camera:WorldToViewportPoint(p+Vector3.new(0,1,0))
            if onScreen and point.Z>0 then
                local ok=pcall(function()
                    local vim=game:GetService("VirtualInputManager")
                    vim:SendMouseButtonEvent(math.floor(point.X),math.floor(point.Y),0,true,game,0)
                    task.wait(0.08)
                    vim:SendMouseButtonEvent(math.floor(point.X),math.floor(point.Y),0,false,game,0)
                end)
                if ok then H.log("Gacha NPC screen click attempted"); return true end
            end
        end
        H.log("No supported Gacha NPC interaction found")
        return false
    end
    local function dialogButton()
        local choices={}
        local related=false
        for o,t in pairs(hudText()) do
            local low=t:lower()
            local path=o:GetFullName():lower()
            local dialog=path:find("dialog",1,true) or path:find("gacha",1,true) or path:find("zioles",1,true)
            if dialog and (low:find("random fruit",1,true) or low:find("zioles",1,true) or low:find("blox fruit gacha",1,true) or path:find("gacha",1,true) or path:find("zioles",1,true)) then related=true end
            local button=o:IsA("GuiButton") and o or o:FindFirstAncestorWhichIsA("GuiButton")
            if dialog and button and visible(button) then
                local clean=low:gsub("<[^>]*>",""):gsub("^%s+",""):gsub("%s+$","")
                local rank
                if clean=="buy" or clean=="purchase" or clean=="roll" or clean=="random fruit" or clean=="buy random fruit" or clean=="kaufen" then rank=3
                elseif clean=="yes" or clean=="confirm" or clean=="ja" or clean=="bestätigen" then rank=2
                elseif clean=="continue" or clean=="weiter" then rank=1 end
                if rank then table.insert(choices,{button=button,rank=rank,text=clean}) end
            end
        end
        if not related then return end
        table.sort(choices,function(x,y) return x.rank>y.rank end)
        return choices[1] and choices[1].button,choices[1] and choices[1].text
    end
    -- Close only a recognized Gacha/NPC dialog; never hide arbitrary game UI.
    local function closeCandidate(before)
        local texts=hudText()
        local roots={}
        for o,t in pairs(texts) do
            local lower=t:lower()
            local path=o:GetFullName():lower()
            local relevant=path:find("gacha",1,true) or path:find("zioles",1,true)
                or lower:find("zioles",1,true) or lower:find("random fruit",1,true)
                or lower:find("blox fruit gacha",1,true)
            if relevant then
                local p=o.Parent
                while p and p~=H.pg do
                    local name=p.Name:lower()
                    if name:find("gacha",1,true) or name:find("zioles",1,true)
                        or name:find("dialog",1,true) then roots[p]=true end
                    if p:IsA("ScreenGui") then break end
                    p=p.Parent
                end
            end
        end
        local best,rank
        for root in pairs(roots) do
            for _,o in ipairs(root:GetDescendants()) do
                if o:IsA("GuiButton") and visible(o) and o.AbsoluteSize.X>0 and o.AbsoluteSize.Y>0 then
                    local t=o:IsA("TextButton") and o.Text or ""
                    local label=t:lower():gsub("<[^>]*>",""):gsub("^%s+",""):gsub("%s+$","")
                    local n=H.norm(o.Name)
                    local priority
                    if label=="close" or label=="schließen" or label=="x" or label=="×" or n=="close" or n=="closebutton" then priority=3
                    elseif label=="ok" or label=="okay" or label=="done" or label=="fertig" then priority=2
                    elseif label=="cancel" or label=="never mind" or label=="no thanks" or label=="abbrechen" or label=="nein danke" then priority=1 end
                    if priority and (not rank or priority>rank) then best=o; rank=priority end
                end
            end
        end
        return best,next(roots)~=nil
    end
    local function closeGacha(v,before)
        for _=1,12 do
            if not H.active(v) or s.priority~="Gacha" then return false end
            local btn,open=closeCandidate(before)
            if not open then return true end
            if btn then
                H.status("gacha","Closing Gacha dialog")
                if pressButton(btn) then task.wait(0.4) else break end
            else task.wait(0.25) end
        end
        local _,open=closeCandidate(before)
        if open then H.log("Gacha close unconfirmed; returning to selected farm mode") end
        return not open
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
    local function buy(v,npc)
        if not H.active(v) or not c.gacha then return end
        local money,price=H.data("Beli"),H.price()
        if not money or not price or money<price+c.reserve then return end
        local before=H.inventory()
        local beforeHUD=hudText()
        g.dialogBefore=beforeHUD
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
        -- If the remote neither bought a fruit nor returned a cooldown, try the actual NPC dialog.
        if not item and not spent and not remaining and H.active(v) and c.gacha then
            H.status("gacha","Opening Zioles dialog")
            local opened=openNpc(npc,v)
            local previousButton,previousText
            if opened then
                for _=1,24 do
                    if not H.active(v) or not c.gacha then break end
                    task.wait(0.5)
                    item,name=H.newFruit(before)
                    after=H.data("Beli")
                    spent=after and after<money
                    local n,raw=hudCooldown(beforeHUD)
                    if n then remaining=n; source="Game HUD"; print("[Gacha raw HUD]",raw) end
                    if item or spent or remaining then break end
                    local button,buttonText=dialogButton()
                    if button and (button~=previousButton or buttonText~=previousText) then
                        H.status("gacha","Dialog: "..buttonText)
                        if pressButton(button) then previousButton=button; previousText=buttonText end
                    end
                end
            end
            H.log("Gacha dialog result: "..(item and "fruit" or spent and "payment" or remaining and "cooldown" or "unconfirmed"))
        end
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
            local npc=travel(v)
            if npc then buy(v,npc) elseif H.active(v) then g.nextAttempt=os.clock()+600; g.cooldownSource=nil end
        end)
        if H.active(v) and g.dialogBefore then
            local closed,closeErr=pcall(closeGacha,v,g.dialogBefore)
            if not closed then warn("[Gacha close]",closeErr) end
        end
        g.dialogBefore=nil
        g.busy=false
        if not ok then g.nextAttempt=os.clock()+600; g.cooldownSource=nil; H.status("gacha","Error: "..tostring(err)); warn("[Gacha]",err) end
    end
end
