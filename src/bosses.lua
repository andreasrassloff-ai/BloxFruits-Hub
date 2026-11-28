return function(H)
    local s,c=H.state,H.config
    local b=s.boss
    local function visible(o)
        while o and o~=H.pg do
            if o:IsA("GuiObject") and not o.Visible then return false end
            if o:IsA("ScreenGui") and not o.Enabled then return false end
            o=o.Parent
        end
        return true
    end
    -- Read visible objective text across the HUD, not just a frame named Quest.
    local function clean(t)
        return tostring(t):gsub("<[^>]*>"," "):lower():gsub("%s+"," ")
    end
    local function scope(o)
        local tracked=false
        while o and o~=H.pg do
            local n=H.norm(o.Name)
            if n:find("dialog",1,true) or n:find("prompt",1,true)
                or n:find("questoffer",1,true) or n:find("questselection",1,true)
                or n:find("notification",1,true) or n:find("chat",1,true) then
                return false,false
            end
            if n:find("quest",1,true) or n:find("objective",1,true) then tracked=true end
            o=o.Parent
        end
        return true,tracked
    end
    local function questState()
        local found=false
        local texts={}
        for _,o in ipairs(H.pg:GetDescendants()) do
            if (o:IsA("TextLabel") or o:IsA("TextButton"))
                and not o:IsDescendantOf(H.ui.gui) and visible(o) then
                local allowed,tracked=scope(o)
                if allowed then
                    local t=clean(o.Text)
                    local n=H.norm(o.Name)
                    local objective=t:find("defeat",1,true) or t:find("kill",1,true)
                        or t:find("eliminate",1,true) or t:find("besiege",1,true)
                        or t:find("besieg",1,true) or t:find("töte",1,true)
                    local progress=t:match("%d+%s*/%s*%d+")~=nil
                    local named=tracked and (n:find("questtitle",1,true) or n:find("objective",1,true) or n=="title" or n=="description")
                    local namedBoss=false
                    if named then
                        for _,info in ipairs(c.bosses) do
                            if t:find(info.name:lower(),1,true) or (info.alias and t:find(info.alias:lower(),1,true)) then namedBoss=true; break end
                        end
                    end
                    if (objective and (tracked or progress)) or (tracked and progress) or namedBoss then
                        if t:match("%S") then table.insert(texts,t); found=true end
                    end
                end
            end
        end
        if found then return true,table.concat(texts," | ") end
        return false,""
    end
    local function containsName(text,name)
        local escaped=clean(name):gsub("([^%w])","%%%1")
        return text:find("%f[%w]"..escaped.."%f[%W]")~=nil
    end
    local function match(info)
        local on,t=questState()
        return on==true and (containsName(t,info.name) or (info.alias and containsName(t,info.alias)))==true
    end
    local function logQuestCandidates()
        local n=0
        for _,o in ipairs(H.pg:GetDescendants()) do
            if (o:IsA("TextLabel") or o:IsA("TextButton")) and visible(o)
                and not o:IsDescendantOf(H.ui.gui) then
                local t=clean(o.Text)
                local relevant=t:find("defeat",1,true) or t:find("quest",1,true) or t:match("%d+%s*/%s*%d+")
                for _,info in ipairs(c.bosses) do
                    if containsName(t,info.name) or (info.alias and containsName(t,info.alias)) then relevant=true; break end
                end
                if relevant and n<15 then
                    n+=1; print("[Quest HUD candidate]",o:GetFullName(),o.Text)
                end
            end
        end
    end
    -- HP-only safety: equipped fruit abilities must not block boss combat.
    function H.bossRisk()
        local _,_,h=H.char()
        if not h or h.Health<=0 or h.MaxHealth<=0 then return "Character unavailable" end
        local hp=h.Health/h.MaxHealth
        if hp<c.bossRetreatHP then b.recovering=true end
        if b.recovering and hp>=c.bossResumeHP then b.recovering=false end
        if b.recovering then return "Recovering HP: "..math.floor(hp*100).."%" end
    end
    function H.bossCombatRisk()
        local _,_,h=H.char()
        if not h or h.Health<=0 or h.MaxHealth<=0 then return "Character unavailable" end
        if h.Health/h.MaxHealth<c.bossRetreatHP then b.recovering=true; return "HP below 40%" end
    end
    function H.bossSafetyNeeded()
        if not b.engaged then return false end
        if b.retreating then return true end
        local risk=H.bossCombatRisk()
        if risk then b.retreating=true; b.riskReason=risk; b.retreatTarget=nil end
        return b.retreating==true
    end
    function H.bossSafetyStep(v)
        local info=b.engaged
        local _,r,h=H.char()
        if not info or not r or not h or h.Health<=0 or h.MaxHealth<=0 then
            b.engaged=nil; b.retreating=false; b.retreatTarget=nil; return
        end
        local _,_,enemyRoot=H.enemy(info.name,info.alias)
        local enemyPos=enemyRoot and enemyRoot.Position or info.spawn
        local delta=r.Position-enemyPos
        local horizontal=Vector3.new(delta.X,0,delta.Z)
        local hp=h.Health/h.MaxHealth
        local safeDistance=c.bossRetreatDistance
        if horizontal.Magnitude<safeDistance-15 then
            H.status("boss","Retreating | HP: "..math.floor(hp*100).."%")
            if not b.retreatTarget then
                local away=horizontal
                if away.Magnitude<1 then
                    local fallback=info.giver-enemyPos
                    away=Vector3.new(fallback.X,0,fallback.Z)
                end
                if away.Magnitude<1 then away=Vector3.new(1,0,0) end
                local p=enemyPos+away.Unit*(safeDistance+25)
                b.retreatTarget=Vector3.new(p.X,r.Position.Y,p.Z)
            end
            local target=b.retreatTarget
            H.fly(target,v)
            b.retreatTarget=nil
            return
        end
        b.retreatTarget=nil
        if hp>=c.bossResumeHP then
            b.engaged=nil; b.retreating=false; b.recovering=false; b.attackState=nil
            H.status("boss","HP recovered; resuming")
            H.log("Boss HP recovery completed")
        else
            H.status("boss","Keeping distance | HP: "..math.floor(hp*100).."%")
            task.wait(0.35)
        end
    end
    local function choose()
        local fallback
        for _,info in ipairs(c.bosses) do
            if (H.data("Level") or 0)>=info.level and (b.cooldowns[info.name] or 0)<=os.clock() then
                fallback=fallback or info
                if H.enemy(info.name,info.alias) then return info end
            end
        end
        return fallback
    end
    local function accept(info,v)
        H.status("boss","Flying to quest giver: "..info.name)
        if not H.fly(info.giver+Vector3.new(0,2,0),v) then H.status("boss","Could not reach quest giver"); return false end
        task.wait(0.5)
        if not H.active(v) then return false end
        if questState()==true then return match(info) end
        local remote=H.remote()
        if not remote then H.status("boss","Quest remote unavailable"); return false end
        H.status("boss","Accepting: "..info.name)
        local ok,result=pcall(function() return remote:InvokeServer("StartQuest",info.quest,3) end)
        print("[Quest response]",ok,result)
        if not ok then return false end
        for _=1,20 do
            if not H.active(v) then return false end
            if match(info) then b.owned=info.name; b.wait=nil; H.log("Quest accepted: "..info.name); return true end
            task.wait(0.25)
        end
        H.status("boss","Quest unconfirmed; see F9 HUD candidates")
        logQuestCandidates()
        return false
    end
    local function fight(info,v)
        if not match(info) or H.bossRisk() then return end
        b.engaged=info
        local o,h,r=H.enemy(info.name,info.alias)
        if not o then
            H.status("boss","Flying to boss: "..info.name)
            if not H.fly(info.spawn+Vector3.new(0,4,0),v) then return end
            b.wait=b.wait or os.clock()
            for _=1,10 do
                if not H.active(v) then return end
                o,h,r=H.enemy(info.name,info.alias)
                if o then break end
                task.wait(1)
            end
        end
        if not o then
            H.status("boss","Waiting for "..info.name)
            if b.owned==info.name and b.wait and os.clock()-b.wait>60 and match(info) and H.active(v) then
                local remote=H.remote()
                if remote then pcall(function() remote:InvokeServer("AbandonQuest") end) end
                if not match(info) then b.cooldowns[info.name]=os.clock()+180; b.selected=nil; b.owned=nil; b.wait=nil; b.engaged=nil end
            end
            return
        end
        b.wait=nil
        local start=os.clock()
        while H.active(v) and s.priority=="Boss" do
            if h.Health<=0 then s.counts.bosses+=1; H.notify("Boss defeated",info.name); b.cooldowns[info.name]=os.clock()+120; b.selected=nil; b.owned=nil; b.engaged=nil; return end
            if H.bossSafetyNeeded() then H.updatePriority(); return end
            if not o:IsDescendantOf(H.world) or not match(info) or os.clock()-start>180 then return end
            H.status("boss","Attacking "..info.name); H.status("bossHP",string.format("Boss HP: %.0f / %.0f",h.Health,h.MaxHealth))
            H.attack(o,r,v); task.wait(0.03)
        end
    end
    function H.bossStep(v)
        local risk=H.bossRisk()
        if risk then H.status("boss",risk.." | boss paused"); return end
        if os.clock()<b.retryAt then return end
        if questState()==true then
            b.selected=nil
            for _,info in ipairs(c.bosses) do if match(info) then b.selected=info; break end end
            if not b.selected then H.status("boss","Different quest active"); return end
        else b.selected=b.selected or choose() end
        local info=b.selected
        if not info then H.status("boss","No eligible boss"); return end
        if not match(info) and not accept(info,v) then
            if H.active(v) then b.retryAt=os.clock()+10 end
            return
        end
        if H.active(v) then
            local ok,err=pcall(fight,info,v)
            H.releaseBossPose()
            if not ok then error(err) end
        end
    end
end
