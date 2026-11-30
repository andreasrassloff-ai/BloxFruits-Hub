return function(H)
    local s,c=H.state,H.config
    local P=game:GetService("Players")
    H.world=game:GetService("Workspace")
    H.run=game:GetService("RunService")
    H.rs=game:GetService("ReplicatedStorage")
    H.chat=game:GetService("TextChatService")
    H.starter=game:GetService("StarterGui")
    H.player=P.LocalPlayer
    H.pg=H.player:WaitForChild("PlayerGui")
    function H.norm(n) return tostring(n):lower():gsub("[%s_%-]","") end
    function H.fmt(t)
        t=math.max(0,math.floor(t))
        return string.format("%02d:%02d:%02d",math.floor(t/3600),math.floor(t/60)%60,t%60)
    end
    function H.log(msg)
        print("[Hub 2.8] "..msg)
        table.insert(s.history,1,os.date("%H:%M:%S").." | "..msg)
        if #s.history>80 then table.remove(s.history) end
    end
    function H.notify(title,msg)
        H.log(msg)
        if c.alerts then pcall(function() H.starter:SetCore("SendNotification",{Title=title,Text=msg,Duration=8}) end) end
    end
    function H.pruneConnections()
        for i=#s.connections,1,-1 do
            if not s.connections[i].Connected then table.remove(s.connections,i) end
        end
    end
    function H.connect(signal,fn)
        local connection=signal:Connect(fn)
        table.insert(s.connections,connection)
        return connection
    end
    function H.char()
        local ch=H.player.Character
        if ch then return ch,ch:FindFirstChild("HumanoidRootPart"),ch:FindFirstChildOfClass("Humanoid") end
    end
    function H.part(o)
        if not o then return end
        if o:IsA("BasePart") then return o end
        for _,n in ipairs({"HumanoidRootPart","Handle"}) do
            local p=o:FindFirstChild(n,true)
            if p and p:IsA("BasePart") then return p end
        end
        if o:IsA("Model") and o.PrimaryPart then return o.PrimaryPart end
        return o:FindFirstChildWhichIsA("BasePart",true)
    end
    function H.pos(o) local p=H.part(o) return p and p.Position end
    function H.stable(o) return o:IsA("Model") and o:GetPivot().Position or H.pos(o) end
    function H.distance(o)
        local _,r=H.char()
        local p=H.pos(o)
        return r and p and (r.Position-p).Magnitude or math.huge
    end
    function H.insideCharacter(o)
        local p=o.Parent
        while p and p~=H.world do
            if p:IsA("Tool") or p:IsA("Backpack") or (p:IsA("Model") and p:FindFirstChildOfClass("Humanoid")) then return true end
            p=p.Parent
        end
        return false
    end
    local function numeric(value)
        if type(value)=="string" then value=value:gsub(",",""):gsub("%s","") end
        local n=tonumber(value)
        if n and n==n and n<math.huge then return n end
    end
    local function readValue(o)
        if not o then return end
        if o:IsA("ValueBase") then return numeric(o.Value) end
        return numeric(o:GetAttribute("Value"))
    end
    local function validLevel(n)
        return n and n>=1 and n<=100000 and n%1==0 and n or nil
    end
    local function reportLevel(n,source)
        if n and (s.levelSource~=source or s.lastReportedLevel~=n) then
            s.levelSource=source
            s.lastReportedLevel=n
            H.log("Player level: "..n.." ["..source.."]")
        end
        return n
    end
    local hudAt=-math.huge
    local hudLevel,hudSource
    local function readLevelHUD()
        if os.clock()-hudAt<1 then return hudLevel,hudSource end
        hudAt=os.clock(); hudLevel=nil; hudSource=nil
        local candidates={}
        for _,o in ipairs(H.pg:GetDescendants()) do
            if (o:IsA("TextLabel") or o:IsA("TextButton")) and (not H.ui or not H.ui.gui or not o:IsDescendantOf(H.ui.gui)) then
                local p=o
                local shown,allowed,main=true,true,false
                while p and p~=H.pg do
                    local name=H.norm(p.Name)
                    if (p:IsA("GuiObject") and not p.Visible) or (p:IsA("ScreenGui") and not p.Enabled) then shown=false end
                    if name:find("quest",1,true) or name:find("enemy",1,true) or name:find("boss",1,true)
                        or name:find("dialog",1,true) or name:find("shop",1,true) or name:find("gacha",1,true)
                        or name:find("notification",1,true) or name:find("playerlist",1,true) or name:find("leaderboard",1,true)
                        or name:find("target",1,true) then allowed=false end
                    if name=="main" or name=="hud" or name=="mainui" or name=="playerhud" or name=="playerstats" then main=true end
                    p=p.Parent
                end
                if shown and allowed and main then
                    local t=o.Text:lower():gsub("<[^>]*>",""):gsub(",","")
                    local n=validLevel(numeric(t:match("^%s*lv%.?%s*[:%.]?%s*(%d+)%s*$") or t:match("^%s*level%s*[:%.]?%s*(%d+)%s*$") or t:match("^%s*stufe%s*[:%.]?%s*(%d+)%s*$")))
                    if not n and (H.norm(o.Name)=="level" or H.norm(o.Name)=="playerlevel") then
                        n=validLevel(numeric(t:match("^%s*(%d+)%s*$")))
                    end
                    if n then candidates[n]=o:GetFullName() end
                end
            end
        end
        local n,path=next(candidates)
        if n and not next(candidates,n) then hudLevel=n; hudSource="HUD: "..path end
        return hudLevel,hudSource
    end
    function H.data(n)
        local player=H.player
        local d=player:FindFirstChild("Data")
        local v=d and d:FindFirstChild(n)
        local value=readValue(v)
        if n~="Level" then return value end
        if validLevel(value) then return reportLevel(value,"Data.Level") end
        for _,root in ipairs({d or player,player}) do
            local attribute=validLevel(numeric(root:GetAttribute("Level")))
            if attribute then return reportLevel(attribute,root.Name.." attribute Level") end
        end
        for _,name in ipairs({"Data","leaderstats","Stats","PlayerData","Profile"}) do
            local root=player:FindFirstChild(name)
            if root then
                local o=root:FindFirstChild("Level") or root:FindFirstChild("Level",true)
                local lv=validLevel(readValue(o))
                if lv then return reportLevel(lv,o:GetFullName()) end
                lv=validLevel(numeric(root:GetAttribute("Level")))
                if lv then return reportLevel(lv,name.." attribute Level") end
            end
        end
        local direct=validLevel(readValue(player:FindFirstChild("Level")))
        if direct then return reportLevel(direct,"Player.Level") end
        local lv,source=readLevelHUD()
        if lv then return reportLevel(lv,source) end
        s.levelSource=nil
        return nil
    end
    function H.price()
        local lv=H.data("Level")
        return lv and lv>=50 and 25000+150*(lv-1) or nil
    end
    function H.remote()
        local f=H.rs:FindFirstChild("Remotes")
        local r=f and f:FindFirstChild("CommF_")
        return r and r:IsA("RemoteFunction") and r or nil
    end
    -- Bound wait time for quest/entrance requests. Never resend the same
    -- command while its original request is still awaiting a response.
    local pendingRequests={}
    function H.questRequest(remote,command,...)
        if not remote then return false,"Remote unavailable" end
        if pendingRequests[command] then return false,"Previous request still pending: "..command end
        local args=table.pack(...)
        local call={done=false}
        pendingRequests[command]=call
        task.spawn(function()
            call.result=table.pack(pcall(function()
                return remote:InvokeServer(command,table.unpack(args,1,args.n))
            end))
            call.done=true
            if pendingRequests[command]==call then pendingRequests[command]=nil end
        end)
        local deadline=os.clock()+12
        while s.running and not call.done and os.clock()<deadline do task.wait(0.2) end
        if not call.done then
            H.log("Request waiting too long: "..command)
            return false,"Request timed out: "..command
        end
        return table.unpack(call.result,1,call.result.n)
    end
    function H.inventory()
        local out={}
        local function scan(o)
            if o then for _,v in ipairs(o:GetChildren()) do if v:IsA("Tool") then out[v]=true end end end
        end
        scan(H.player:FindFirstChild("Backpack")); scan(H.player.Character)
        return out
    end
    function H.owned(o)
        local b=H.player:FindFirstChild("Backpack")
        local ch=H.player.Character
        return (b and o:IsDescendantOf(b)) or (ch and o:IsDescendantOf(ch)) or false
    end
    function H.active(v) return s.running and s.epoch==v and s.priority~="None" end
    -- Share an enemy index across all target lookups instead of traversing
    -- every enemy's descendants once for each boss name.
    local enemyIndex={}
    local enemyFolder
    local enemyIndexAt=-math.huge
    local function normalized(n)
        return tostring(n):lower():gsub("%b[]",""):gsub("%b()",""):gsub("%s+lv%.?%s*%d+.*$",""):gsub("%s+"," "):gsub("^%s+",""):gsub("%s+$","")
    end
    local function refreshEnemies(folder)
        if folder==enemyFolder and os.clock()-enemyIndexAt<1 then return end
        enemyFolder=folder
        enemyIndexAt=os.clock()
        enemyIndex={}
        for _,o in ipairs(folder:GetDescendants()) do
            if o:IsA("Model") and o:FindFirstChildOfClass("Humanoid") then
                local key=normalized(o.Name)
                local list=enemyIndex[key]
                if not list then list={}; enemyIndex[key]=list end
                table.insert(list,o)
            end
        end
    end
    function H.enemy(name,alias)
        local folder=H.world:FindFirstChild("Enemies")
        if not folder then return end
        refreshEnemies(folder)
        local _,playerRoot=H.char()
        local best,bestHum,bestRoot,bestDistance
        local keys={normalized(name),normalized(name).."s"}
        if alias then table.insert(keys,normalized(alias)); table.insert(keys,normalized(alias).."s") end
        for _,key in ipairs(keys) do
            for _,o in ipairs(enemyIndex[key] or {}) do
                if o:IsDescendantOf(folder) then
                    local h=o:FindFirstChildOfClass("Humanoid")
                    local r=H.part(o)
                    if h and r and h.Health>0 then
                        local d=playerRoot and (playerRoot.Position-r.Position).Magnitude or 0
                        if not bestDistance or d<bestDistance then
                            best,bestHum,bestRoot,bestDistance=o,h,r,d
                        end
                    end
                end
            end
        end
        return best,bestHum,bestRoot
    end
    function H.status(key,msg)
        if H.ui and H.ui[key] and H.ui[key].Parent then H.ui[key].Text=msg end
    end
end
