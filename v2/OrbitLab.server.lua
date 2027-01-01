-- Install the complete model in ServerScriptService, in an isolated Studio test copy.
local Run=game:GetService("RunService")
if not Run:IsStudio() or not Run:IsServer() then return end
local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local Physics=game:GetService("PhysicsService")
if Storage:FindFirstChild("OrbitStudio2") then return end
local event=Instance.new("RemoteEvent")
event.Name="OrbitStudio2"
event.Parent=Storage
local group="OrbitStudioGhost"
if not Physics:IsCollisionGroupRegistered(group) then Physics:RegisterCollisionGroup(group) end
for _,g in ipairs(Physics:GetRegisteredCollisionGroups()) do
    Physics:CollisionGroupSetCollidable(group,g.name,false)
end
local states={}
local V,CF=Vector3.new,CFrame.new
local function model(p)
    local ch=p and p.Character
    local h=ch and ch:FindFirstChildOfClass("Humanoid")
    local r=ch and ch:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health>0 then return ch,h,r end
end
local function remove(s,k)
    if s[k] then s[k]:Destroy() s[k]=nil end
end
local function restore(s,key)
    for obj,v in pairs(s[key]) do
        if obj.Parent then obj[key]=v end
    end
    s[key]={}
end
local function save(s,o,key,value)
    if s[key][o]==nil then s[key][o]=o[key] end
    o[key]=value
end
local function dress(s,o)
    if o:IsA("BasePart") and s.ghost then save(s,o,"CollisionGroup",group) end
    if s.hide and (o:IsA("BasePart") or o:IsA("Decal")) then save(s,o,"Transparency",1) end
end
local function outfit(s)
    remove(s,"props")
    local ch=s.ch
    local hand=ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
    local head=ch:FindFirstChild("Head")
    local folder=Instance.new("Folder")
    folder.Name="OrbitCostume"
    folder.Parent=ch
    s.props=folder
    local function add(base,size,offset,color)
        if not base then return end
        local p=Instance.new("Part")
        p.Size=size
        p.Color=Color3.fromRGB(unpack(color))
        p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true
        p.CFrame=base.CFrame*offset
        local w=Instance.new("WeldConstraint")
        w.Part0=base w.Part1=p w.Parent=p
        p.Parent=folder
    end
    if s.gun then
        add(hand,V(.48,.52,2),CF(0,-.12,-.8),{255,185,65})
        add(hand,V(.4,.96,.46),CF(0,-.5,-.1),{47,54,87})
    elseif s.knife then
        add(hand,V(.18,1.9,.45),CF(0,.82,-.42),{105,232,255})
        add(hand,V(.75,.2,.7),CF(0,-.05,-.42),{255,185,65})
    end
    if s.hat then
        add(head,V(4,.25,4),CF(0,.77,0),{246,92,155})
        add(head,V(2,1.3,2),CF(0,1.46,0),{156,94,255})
    end
    if s.spark and head then
        local fx=Instance.new("Sparkles")
        fx.SparkleColor=Color3.fromRGB(89,255,200)
        fx.Parent=head s.fx=fx
    end
end
local function clear(p)
    local s=states[p]
    if not s then return end
    if s.watch then s.watch:Disconnect() end
    for _,k in ipairs({"motor","mount","props","fx"}) do remove(s,k) end
    for _,k in ipairs({"CollisionGroup","Transparency","WalkSpeed","JumpPower","JumpHeight"}) do restore(s,k) end
    states[p]=nil
end
local function fresh(p,ch)
    clear(p)
    local s={ch=ch,CollisionGroup={},Transparency={},WalkSpeed={},JumpPower={},JumpHeight={},last=0,stamp=0}
    states[p]=s
    if ch then s.watch=ch.DescendantAdded:Connect(function(o) dress(s,o) end) end
    event:FireClient(p,{})
    return s
end
local options={"speed","high","double","fly","ghost","hide","gun","knife","hat","spark"}
local function sync(p,s)
    local data={}
    for _,k in ipairs(options) do data[k]=s[k] or false end
    event:FireClient(p,data)
end
local function motion(s,r)
    if s.fly or s.ghost then
        if s.motor then return end
        local a=Instance.new("Attachment") a.Parent=r s.mount=a
        local m=Instance.new("LinearVelocity")
        m.Attachment0=a m.RelativeTo=Enum.ActuatorRelativeTo.World
        m.VectorVelocity=V(0,0,0) m.ForceLimitsEnabled=false m.Parent=r s.motor=m
    else remove(s,"motor") remove(s,"mount") end
end
event.OnServerEvent:Connect(function(p,k,arg)
    local ch,h,r=model(p)
    if not ch or type(k)~="string" then return end
    local s=states[p]
    if not s or s.ch~=ch then s=fresh(p,ch) end
    local now=os.clock()
    if k=="move" then
        if s.motor and typeof(arg)=="Vector3" and arg.Magnitude<=1.01 and now-s.stamp>.025 then
            s.stamp=now s.motor.VectorVelocity=arg*(s.speed and 48 or 24)
        end
        return
    end
    if k=="leap" then
        if s.double and not s.used and not s.motor and h:GetState()==Enum.HumanoidStateType.Freefall then
            s.used=true
            local v=r.AssemblyLinearVelocity
            r.AssemblyLinearVelocity=V(v.X,s.high and 78 or 52,v.Z)
        end
        return
    end
    if now-s.last<.065 then return end
    s.last=now
    if k=="reset" then fresh(p,ch) return end
    if k=="visit" then
        if typeof(arg)~="Instance" or arg.Parent~=Players or not arg:IsA("Player") or arg==p then return end
        local other,_,dest=model(arg)
        if not dest then event:FireClient(p,"Игрок ещё не появился") return end
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={ch,other}
        params.RespectCanCollide=true
        for _,offset in ipairs({V(4,0,0),V(-4,0,0),V(0,0,4),V(0,0,-4)}) do
            local pt=dest.Position+offset
            local floor=workspace:Raycast(pt+V(0,2,0),V(0,-12,0),params)
            if floor and not workspace:Raycast(dest.Position,offset,params) then
                local goal=floor.Position+V(0,h.HipHeight+r.Size.Y/2+(h.RigType==Enum.HumanoidRigType.R6 and 2 or 0)+.3,0)
                ch:PivotTo(CFrame.lookAt(goal,V(dest.Position.X,goal.Y,dest.Position.Z)))
                r.AssemblyLinearVelocity=V(0,0,0)
                event:FireClient(p,"Переход к @"..arg.Name) return
            end
        end
        event:FireClient(p,"Нет свободной точки рядом") return
    end
    if not table.find(options,k) then return end
    s[k]=not s[k]
    if k=="speed" then
        if s.speed then save(s,h,"WalkSpeed",32) else restore(s,"WalkSpeed") end
    elseif k=="high" then
        if s.high then save(s,h,"JumpPower",78) save(s,h,"JumpHeight",16)
        else restore(s,"JumpPower") restore(s,"JumpHeight") end
    elseif k=="ghost" or k=="hide" then
        if s[k] then for _,o in ipairs(ch:GetDescendants()) do dress(s,o) end
        else restore(s,k=="ghost" and "CollisionGroup" or "Transparency") end
        motion(s,r)
    elseif k=="fly" then motion(s,r)
    elseif k~="double" then
        if k=="gun" then s.knife=false elseif k=="knife" then s.gun=false end
        remove(s,"fx") outfit(s)
    end
    sync(p,s)
end)
Run.Heartbeat:Connect(function()
    for p,s in pairs(states) do
        if s.motor and os.clock()-s.stamp>.35 then s.motor.VectorVelocity=V(0,0,0) end
        if s.used then
            local _,h=model(p)
            if h and h.FloorMaterial~=Enum.Material.Air then s.used=false end
        end
    end
end)
local function join(p)
    p.CharacterRemoving:Connect(function() clear(p) end)
    p.CharacterAdded:Connect(function(ch) fresh(p,ch) end)
    local pg=p:WaitForChild("PlayerGui",20)
    if pg and not pg:FindFirstChild("OrbitRuntime") then
        local runtime=Instance.new("ScreenGui")
        runtime.Name="OrbitRuntime" runtime.ResetOnSpawn=false
        local client=script:WaitForChild("OrbitClient"):Clone()
        client.Parent=runtime runtime.Parent=pg
    end
end
Players.PlayerRemoving:Connect(clear)
Players.PlayerAdded:Connect(join)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(join,p) end
