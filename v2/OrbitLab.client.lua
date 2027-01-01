-- OrbitClient, child of the server script in OrbitLab.rbxmx.
local Run = game:GetService("RunService")
if not Run:IsStudio() or not Run:IsClient() then return end
local User = game:GetService("UserInputService")
local parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local old = parent:FindFirstChild("OrbitLab")
if old then old:Destroy() end
local V, CF, C = Vector3.new, CFrame.new, Color3.fromRGB
local mint, ice, gold, pink = C(92,246,199), C(130,206,255), C(255,199,83), C(255,112,151)
local dark, card, white, gray = C(14,18,31), C(34,42,63), C(239,244,255), C(162,176,207)
local function new(kind, p, props)
    local o = Instance.new(kind)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=p
    return o
end
local gui=new("ScreenGui",parent,{Name="OrbitLab",ResetOnSpawn=false,DisplayOrder=40})
local function box(kind,p,x,y,w,h,color,r)
    local o=new(kind,p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundColor3=color,BorderSizePixel=0})
    if r then new("UICorner",o,{CornerRadius=UDim.new(0,r)}) end
    return o
end
local root=box("Frame",gui,0,0,610,464,dark,18)
root.AnchorPoint=Vector2.new(.5,.5)
root.Position=UDim2.fromScale(.5,.5)
local scale=new("UIScale",root,{Scale=1})
local function resize()
    local s=gui.AbsoluteSize
    scale.Scale=math.max(.1,math.min(1.25,(s.X-16)/610,(s.Y-16)/464))
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local function label(p,x,y,w,h,str,color,size)
    local o=box("TextLabel",p,x,y,w,h,dark)
    o.BackgroundTransparency=1
    o.Text,o.TextColor3,o.TextSize,o.Font=str,color,size,Enum.Font.GothamBold
    o.TextXAlignment=Enum.TextXAlignment.Left
    return o
end
local function button(p,x,y,w,h,str,fn)
    local b=box("TextButton",p,x,y,w,h,card,9)
    b.Text,b.TextSize,b.Font,b.TextColor3=str,14,Enum.Font.GothamBold,white
    b.Activated:Connect(fn)
    return b
end
local Players=game:GetService("Players")
local me=Players.LocalPlayer
local event=game:GetService("ReplicatedStorage"):WaitForChild("OrbitStudio2")
local Tween=game:GetService("TweenService")
local function animate(o,props,duration)
    local t=Tween:Create(o,TweenInfo.new(duration or .2,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props)
    t:Play()
end
local lavender=C(170,151,255)
local gradient=new("UIGradient",root,{Rotation=35,Color=ColorSequence.new(C(255,255,255),C(159,180,221))})
new("UIStroke",root,{Color=C(76,80,113),Thickness=1})
local logo=box("Frame",root,18,16,34,34,lavender,12)
local ring=new("UIStroke",logo,{Thickness=2,Color=lavender,Transparency=.45})
local dot=label(logo,0,0,34,34,"O",dark,23)
dot.TextXAlignment=Enum.TextXAlignment.Center
Tween:Create(ring,TweenInfo.new(1.3,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Thickness=6,Transparency=.93}):Play()
label(root,65,11,190,26,"ORBIT   /   02",white,18)
label(root,66,35,210,16,"STUDIO     •     ОБЩАЯ ИГРА",mint,10)
local status=label(root,20,419,570,32,"",gray,13)
local function note(msg)
    status.Text=msg status.TextTransparency=.7 animate(status,{TextTransparency=0})
end
local panels,tabs,controls={},{},{}
local chosen,watch,outline=nil,false,false
local data={}
local marker=new("Highlight",workspace,{Enabled=false,FillColor=lavender,OutlineColor=mint,
    FillTransparency=.7,DepthMode=Enum.HighlightDepthMode.Occluded})
local previous
local function camera()
    local cam=workspace.CurrentCamera
    if not cam then return end
    local ch=chosen and chosen.Character
    local h=ch and ch:FindFirstChildOfClass("Humanoid")
    marker.Adornee=ch marker.Enabled=outline and ch~=nil
    if h and watch then
        previous=previous or cam.CameraSubject
        cam.CameraSubject=h
    elseif previous then
        local own=me.Character and me.Character:FindFirstChildOfClass("Humanoid")
        local back=previous.Parent and previous or own
        if back then cam.CameraSubject=back previous=nil end
    end
end
local function refresh()
    for k,item in pairs(controls) do
        local on=data[k] or (k=="watch" and watch) or (k=="outline" and outline)
        animate(item.b,{BackgroundColor3=on and C(31,71,75) or card})
        animate(item.track,{BackgroundColor3=on and mint or C(65,75,102)})
        animate(item.knob,{Position=UDim2.fromOffset(on and 20 or 3,3),BackgroundColor3=on and dark or white})
    end
    camera()
end
local line=box("Frame",root,18,105,182,3,mint,2)
local function selectTab(n)
    for i,p in ipairs(panels) do
        p.Visible=i==n
        animate(tabs[i],{TextColor3=i==n and mint or gray})
    end
    local p=panels[n]
    p.Position=UDim2.fromOffset(18,130)
    animate(p,{Position=UDim2.fromOffset(18,120)},.27)
    animate(line,{Position=UDim2.fromOffset(18+(n-1)*196,105)})
    note(({"Полёт и проход сквозь стены    /    WASD   •   E вверх   •   Q вниз",
        "Муляжи видны всем участникам и не наносят урон.",
        "Выбери игрока в списке. Подсветка учитывает стены."})[n])
end
for i,name in ipairs({"Движение","Образ","Игроки"}) do
    local b=button(root,18+(i-1)*196,65,182,38,name,function() selectTab(i) end)
    b.BackgroundTransparency=1
    tabs[i]=b
    local p=box("Frame",root,18,120,574,294,dark)
    p.BackgroundTransparency=1 panels[i]=p
end
local function control(page,x,y,k,name,desc,fn)
    local b=button(panels[page],x,y,280,88,"",fn or function() event:FireServer(k) end)
    b.AutoButtonColor=false
    label(b,16,12,212,28,name,white,16)
    label(b,16,44,251,26,desc,gray,12)
    local track=box("Frame",b,226,18,39,22,C(65,75,102),11)
    local knob=box("Frame",track,3,3,16,16,white,8)
    local stroke=new("UIStroke",b,{Color=lavender,Transparency=1})
    b.MouseEnter:Connect(function() animate(stroke,{Transparency=.28}) end)
    b.MouseLeave:Connect(function() animate(stroke,{Transparency=1}) end)
    controls[k]={b=b,track=track,knob=knob}
end
for i,row in ipairs({
    {"fly","Полёт","Управление по направлению камеры"},
    {"ghost","Сквозь стены","Включает зависание в воздухе"},
    {"speed","Скорость","Бег 32   /   Полёт 48"},
    {"high","Высокий прыжок","Больше высота отрыва"},
    {"double","Двойной прыжок","Нажми пробел ещё раз в воздухе"},
    {"hide","Невидимость","Скрыть детали своего аватара"},
    {"gun","Муляж пистолета","Золотистый корпус"},
    {"knife","Муляж ножа","Ледяное лезвие"},
    {"hat","Шляпа XXL","Яркая шляпа с широкими полями"},
    {"spark","Искры","Зелёные искры вокруг головы"}
}) do
    local j=(i-1)%6
    control(i<=6 and 1 or 2,j%2*294,math.floor(j/2)*100,row[1],row[2],row[3])
end
label(panels[2],10,221,550,35,"Муляжи можно переключать. Сброс снимает все эффекты.",gray,14)
local list=box("ScrollingFrame",panels[3],0,0,280,288,card,12)
list.ScrollBarThickness=4
local function roster(excluded)
    list:ClearAllChildren()
    local n=0
    local people=Players:GetPlayers()
    table.sort(people,function(a,b) return a.Name<b.Name end)
    for _,p in ipairs(people) do
        if p~=me and p~=excluded then
            local b=button(list,8,8+46*n,259,40,"@"..p.Name,function()
                chosen=p watch=false roster() refresh() note("Выбран @"..p.Name)
            end)
            b.BackgroundColor3=p==chosen and C(33,93,89) or dark
            n=n+1
        end
    end
    if n==0 then label(list,16,18,244,36,"Ждём других игроков…",gray,14) end
    list.CanvasSize=UDim2.fromOffset(0,16+46*n)
end
local function needsPlayer()
    if chosen then return true end
    note("Сначала выбери игрока слева.")
end
control(3,294,0,"watch","Наблюдать","Переключить камеру",function()
    if needsPlayer() then watch=not watch refresh() end
end)
control(3,294,100,"outline","Контур","Выделить выбранного игрока",function()
    if needsPlayer() then outline=not outline refresh() end
end)
local visit=button(panels[3],294,200,280,88,"Перейти к игроку   →",function()
    if needsPlayer() then watch=false refresh() event:FireServer("visit",chosen) end
end)
visit.BackgroundColor3=lavender visit.TextColor3=dark
button(root,382,16,115,35,"Сброс",function()
    watch=false outline=false chosen=nil roster() refresh()
    event:FireServer("reset") note("Сброс настроек персонажа")
end)
local launch,opened
local function toggle()
    opened=not opened
    launch.Visible=not opened
    root.Visible=true
    animate(root,{Position=UDim2.fromScale(.5,opened and .5 or -.65)},.32)
    if not opened then task.delay(.33,function() if not opened then root.Visible=false end end) end
end
button(root,508,16,84,35,"Скрыть",toggle)
launch=button(gui,12,12,118,36,"ORBIT  /  02",toggle)
root.Position=UDim2.fromScale(.5,-.65)
local hooks={}
local function on(signal,fn) table.insert(hooks,signal:Connect(fn)) end
on(Players.PlayerAdded,function() roster() end)
on(Players.PlayerRemoving,function(p)
    if p==chosen then chosen=nil watch=false outline=false refresh() end
    roster(p)
end)
on(event.OnClientEvent,function(msg)
    if type(msg)=="string" then note(msg) else data=msg refresh() end
end)
on(User.InputBegan,function(input,used)
    if used or User:GetFocusedTextBox() then return end
    if input.KeyCode==Enum.KeyCode.RightShift then toggle() end
    if input.KeyCode==Enum.KeyCode.Space and data.double then event:FireServer("leap") end
end)
local elapsed=0
on(Run.Heartbeat,function(dt)
    elapsed=elapsed+dt
    if elapsed<.055 then return end
    elapsed=0
    if chosen then camera() end
    if not (data.fly or data.ghost) then return end
    local h=me.Character and me.Character:FindFirstChildOfClass("Humanoid")
    if not h then return end
    local function key(k) return User:IsKeyDown(k) and 1 or 0 end
    local d=h.MoveDirection+V(0,key(Enum.KeyCode.E)-key(Enum.KeyCode.Q),0)
    if User:GetFocusedTextBox() then d=V(0,0,0) end
    event:FireServer("move",d.Magnitude>1 and d.Unit or d)
end)
gui.Destroying:Connect(function()
    for _,c in ipairs(hooks) do c:Disconnect() end
    watch=false camera() marker:Destroy()
end)
roster() selectTab(1) refresh() toggle()
