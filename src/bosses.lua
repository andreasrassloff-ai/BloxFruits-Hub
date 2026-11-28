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
    local function questState()
        local found=false
        for _,o in ipairs(H.pg:GetDescendants()) do
            if o:IsA("GuiObject") and o.Name:lower()=="quest" and not o:IsDescendantOf(H.ui.gui) then
                found=true
                if visible(o) then
                    local t={}
                    for _,x in ipairs(o:GetDescendants()) do if x:IsA("TextLabel") and visible(x) then table.insert(t,x.Text) end end
                    return true,table.concat(t," ")
                end
            end
        end
        if found then return false,"" end
        return nil,""
    end
    local function match(info)
        local on,t=questState()
        t=t:lower()
        return on==true and (t:find(info.name:lower(),1,true) or (info.alias and t:find(info.alias:lower(),1,true)))~=nil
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
        H.status("boss","Quest unconfirmed; retrying here")
        return false
    end
    local function fight(info,v)
        if not match(info) then return end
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
                if not match(info) then b.cooldowns[info.name]=os.clock()+180; b.selected=nil; b.owned=nil; b.wait=nil end
            end
            return
        end
        b.wait=nil
        local start=os.clock()
        while H.active(v) and s.priority=="Boss" do
            if h.Health<=0 then s.counts.bosses+=1; H.notify("Boss defeated",info.name); b.cooldowns[info.name]=os.clock()+120; b.selected=nil; b.owned=nil; return end
            if not o:IsDescendantOf(H.world) or not match(info) or os.clock()-start>180 then return end
            H.status("boss","Attacking "..info.name); H.status("bossHP",string.format("Boss HP: %.0f / %.0f",h.Health,h.MaxHealth))
            H.attack(o,r,v); task.wait(0.3)
        end
    end
    function H.bossStep(v)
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
        if H.active(v) then fight(info,v) end
    end
end
