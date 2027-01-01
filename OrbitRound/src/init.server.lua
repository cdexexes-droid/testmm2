local Players = game:GetService("Players")
local Tags = game:GetService("CollectionService")
local studio = game:GetService("RunService"):IsStudio()
local sessions = {}
local function role(p)
    local r = p:GetAttribute("RoundRole") or p:GetAttribute("Role") or (p.Team and p.Team.Name)
    if r then return tostring(r) end
    for _,obj in ipairs({p.Character, p:FindFirstChildOfClass("Backpack")}) do
        if obj:FindFirstChild("Knife") then return "Murderer" end
        if obj:FindFirstChild("Gun") then return "Sheriff" end
    end
    return "Unknown"
end
local function live(p)
    local c = p and p.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local root = c and c:FindFirstChild("HumanoidRootPart")
    if h and h.Health > 0 and root and p:GetAttribute("InRound") ~= false then return root,h end
end
local function target(key)
    if type(key) == "number" then
        for _,p in ipairs(Players:GetPlayers()) do
            if p.UserId == key and live(p) then return p end
        end
    elseif key == "Murderer" or key == "Sheriff" then
        local found
        for _,p in ipairs(Players:GetPlayers()) do
            if live(p) and role(p) == key then
                if found then return nil end
                found = p
            end
        end
        return found
    end
end
local function collect(p,root)
    local stats = p:FindFirstChild("leaderstats")
    local wallet = stats and stats:FindFirstChild("Coins")
    if not wallet or not wallet:IsA("IntValue") then return "Нужен leaderstats.Coins" end
    local best,d = nil,math.huge
    for _,coin in ipairs(Tags:GetTagged("RoundCoin")) do
        if coin:IsDescendantOf(workspace) and (coin:IsA("BasePart") or coin:IsA("Model")) then
            local dist = (coin:GetPivot().Position-root.Position).Magnitude
            if dist < d then best,d = coin,dist end
        end
    end
    if not best then return "Ожидание монет" end
    local amount = best:GetAttribute("Value") or 1
    if type(amount) ~= "number" or not (amount > 0 and amount < math.huge and amount%1 == 0) then
        return "Проверь Value монеты"
    end
    Tags:RemoveTag(best,"RoundCoin")
    wallet.Value = wallet.Value + amount
    best:Destroy()
    return "Монеты  +"..amount.."   /   "..wallet.Value
end
local function clear(p)
    local s = sessions[p]
    sessions[p] = nil
    if s then s.gui:Destroy() end
end
local function attach(p)
    if p:GetAttribute("OrbitPanel") == nil and studio then p:SetAttribute("OrbitPanel",true) end
    local guiRoot = p:WaitForChild("PlayerGui",30)
    if not guiRoot or p.Parent ~= Players then return end
    local function refresh()
        clear(p)
        if p:GetAttribute("OrbitPanel") ~= true then return end
        local gui = Instance.new("ScreenGui")
        gui.Name = "OrbitRound"
        gui.ResetOnSpawn = false
        gui.DisplayOrder = 41
        local bus = Instance.new("RemoteEvent")
        bus.Name = "Action"
        bus.Parent = gui
        local s = {gui=gui,bus=bus,nextAction=0,farm=false}
        sessions[p] = s
        bus.OnServerEvent:Connect(function(sender,action,key)
            if sender ~= p or sessions[p] ~= s or time() < s.nextAction then return end
            s.nextAction = time()+0.16
            local function reply(msg) bus:FireClient(p,"status",msg) end
            if action == "farm" then
                s.farm = key == true
                return bus:FireClient(p,"farm",s.farm)
            end
            local victim = target(action == "kill" and "Murderer" or key)
            if not victim then return reply("Нет однозначной живой цели") end
            if victim == p then return reply("Выбери другого игрока") end
            local root,h = live(victim)
            if action == "kill" then
                h.Health = 0
            elseif action == "fling" then
                if root.Anchored or root.AssemblyMass == math.huge then return reply("Цель закреплена") end
                local source = live(p)
                local v = source and (root.Position-source.Position)*Vector3.new(1,0,1) or Vector3.zero
                local dir = v.Magnitude > 0.01 and v.Unit or Vector3.xAxis
                root:ApplyImpulse((dir*95+Vector3.new(0,78,0))*root.AssemblyMass)
            elseif action == "flick" or action == "watch" then
                bus:FireClient(p,action,victim)
            else return end
            reply("Цель   /   @"..victim.Name)
        end)
        script.OrbitClient:Clone().Parent = gui
        gui.Parent = guiRoot
    end
    p:GetAttributeChangedSignal("OrbitPanel"):Connect(refresh)
    refresh()
end
Players.PlayerRemoving:Connect(clear)
Players.PlayerAdded:Connect(attach)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(attach,p) end
while task.wait(0.55) do
    if next(sessions) then
        local list = {}
        for _,p in ipairs(Players:GetPlayers()) do
            table.insert(list,{p,role(p),live(p) ~= nil})
        end
        for p,s in pairs(sessions) do
            s.bus:FireClient(p,"list",list)
            if s.farm then
                local root = live(p)
                s.bus:FireClient(p,"status",root and collect(p,root) or "Ожидание раунда")
            end
        end
    end
end
