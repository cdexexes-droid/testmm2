local gui = script.Parent
local bus = gui:WaitForChild("Action")
local players = game:GetService("Players")
local me = players.LocalPlayer
local input = game:GetService("UserInputService")
local rgb = Color3.fromRGB
local ink,card,accent,white,muted = rgb(15,18,28),rgb(34,40,58),rgb(117,237,201),rgb(236,241,255),rgb(166,179,206)
local shades = {Murderer=rgb(255,111,137),Sheriff=rgb(100,185,255),Innocent=accent}
local function make(class,parent,props)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local function box(class,parent,x,y,w,h,color)
    local obj=make(class,parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=color or ink,BorderSizePixel=0})
    make("UICorner",obj,{CornerRadius=UDim.new(0,10)})
    return obj
end
local function text(parent,x,y,w,h,title,color,size)
    return make("TextLabel",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,Text=title,TextColor3=color or white,Font=Enum.Font.GothamBold,TextSize=size or 14,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(parent,x,y,w,title,fn)
    local b=box("TextButton",parent,x,y,w,36,card)
    b.Text=title
    b.Font=Enum.Font.GothamBold
    b.TextSize=13
    b.TextColor3=white
    b.Activated:Connect(fn)
    return b
end
local function active(b,on)
    b.BackgroundColor3=on and accent or card
    b.TextColor3=on and ink or white
end
local panel=box("Frame",gui,0,0,372,454)
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
make("UIStroke",panel,{Color=rgb(66,78,99),Thickness=1})
local scale=make("UIScale",panel,{})
local function resize()
    scale.Scale=math.min(1.16,gui.AbsoluteSize.X/392,gui.AbsoluteSize.Y/474)
end
resize()
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
text(panel,18,10,160,33,"ORBIT  /  03",accent,21)
text(panel,175,12,120,28,"ROUND ADMIN",muted,12)
local launch
local function toggle()
    panel.Visible=not panel.Visible
    launch.Visible=not panel.Visible
end
launch=button(gui,12,12,86,"ORBIT",toggle)
launch.Visible=false
button(panel,318,8,38,"×",toggle)
local status=text(panel,18,411,340,33,"Right Shift   /   скрыть меню",accent,13)
local selected="Murderer"
local entries,marks={},{}
local esp,names,farming=true,true,false
local watching
local function restore()
    if not watching then return end
    watching=nil
    local h=me.Character and me.Character:FindFirstChildOfClass("Humanoid")
    if workspace.CurrentCamera and h then workspace.CurrentCamera.CameraSubject=h end
end
local function clean(p)
    local m=marks[p]
    if m then
        m.light:Destroy()
        m.tag:Destroy()
        marks[p]=nil
    end
end
local function show(p,role,alive)
    local c=p.Character
    local head=c and c:FindFirstChild("Head")
    if not esp or not alive or not head or p==me then clean(p) return end
    local m=marks[p]
    if m and m.tag.Adornee~=head then clean(p) m=nil end
    if not m then
        local light=make("Highlight",workspace,{Adornee=c,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillTransparency=.72})
        local tag=make("BillboardGui",gui,{Adornee=head,AlwaysOnTop=true,Size=UDim2.fromOffset(240,26),StudsOffset=Vector3.new(0,2.1,0)})
        local label=text(tag,0,0,240,26,"")
        label.TextXAlignment=Enum.TextXAlignment.Center
        label.TextStrokeTransparency=.18
        m={tag=tag,light=light,label=label}
        marks[p]=m
    end
    local tint=shades[role] or muted
    m.light.FillColor=tint
    m.light.OutlineColor=tint
    m.label.TextColor3=tint
    m.label.Text=p.Name.."  /  "..role
    m.tag.Enabled=names
end
local choices={}
local function choose(key)
    selected=key
    for id,b in pairs(choices) do active(b,id==key) end
end
local function option(parent,key,x,y,w,title)
    local b=button(parent,x,y,w,title,function() choose(key) end)
    choices[key]=b
    return b
end
option(panel,"Murderer",16,56,166,"Мардер")
option(panel,"Sheriff",190,56,166,"Шериф")
choose(selected)
local search=box("TextBox",panel,16,101,340,33,card)
search.PlaceholderText="Поиск по нику или имени"
search.Text=""
search.TextSize=14
search.TextColor3=white
search.PlaceholderColor3=muted
search.ClearTextOnFocus=false
local list=make("ScrollingFrame",panel,{Position=UDim2.fromOffset(16,142),Size=UDim2.fromOffset(340,92),CanvasSize=UDim2.new(),ScrollBarThickness=3,BackgroundTransparency=1,BorderSizePixel=0})
local empty=text(panel,24,164,320,36,"Ожидание игроков",muted)
local function refresh()
    local seen,n={},0
    local query=string.lower(search.Text)
    for _,row in ipairs(entries) do
        local p,r,alive=table.unpack(row)
        if p and p~=me and p.Parent==players then
            show(p,r,alive)
            if watching==p and not alive then restore() end
            if alive and string.find(string.lower(p.Name.." "..p.DisplayName),query,1,true) then
                local id=p.UserId
                local b=choices[id] or option(list,id,0,0,332,"")
                b.Position=UDim2.fromOffset(0,n*41)
                b.Text="@"..p.Name.."    /    "..r
                active(b,id==selected)
                if id~=selected then b.TextColor3=shades[r] or muted end
                seen[id]=true
                n=n+1
            end
        end
    end
    for id,b in pairs(choices) do
        if type(id)=="number" and not seen[id] then b:Destroy() choices[id]=nil end
    end
    empty.Visible=n==0
    empty.Text=query=="" and "Нет других живых игроков" or "Никого не найдено"
    list.CanvasSize=UDim2.fromOffset(0,n*41)
end
search:GetPropertyChangedSignal("Text"):Connect(refresh)
button(panel,16,244,106,"Флик",function() bus:FireServer("flick",selected) end)
button(panel,129,244,113,"Отбросить",function() bus:FireServer("fling",selected) end)
local watch
watch=button(panel,249,244,107,"Смотреть",function()
    if watching then restore() else bus:FireServer("watch",selected) end
end)
local kill=button(panel,16,288,340,"Убить мардера",function() bus:FireServer("kill") end)
kill.TextColor3=shades.Murderer
kill.BackgroundColor3=rgb(63,32,49)
local glow,labels,farm
glow=button(panel,16,332,106,"ESP",function() esp=not esp active(glow,esp) refresh() end)
labels=button(panel,129,332,113,"Имена",function() names=not names active(labels,names) refresh() end)
farm=button(panel,249,332,107,"Автофарм",function() bus:FireServer("farm",not farming) end)
active(glow,esp)
active(labels,names)
local caption=text(panel,18,374,334,32,"",muted,13)
local function render()
    watch.Text=watching and "Вернуться" or "Смотреть"
    local title=selected=="Murderer" and "мардер" or selected=="Sheriff" and "шериф"
    if not title then
        local p=players:GetPlayerByUserId(selected)
        title=p and "@"..p.Name or "игрок вышел"
    end
    caption.Text="Цель   /   "..title
end
render()
bus.OnClientEvent:Connect(function(kind,data)
    if kind=="list" then entries=data refresh()
    elseif kind=="status" then status.Text=data
    elseif kind=="farm" then
        farming=data
        active(farm,data)
        status.Text=data and "Автофарм включён" or "Автофарм выключен"
    elseif data and data.Character then
        local camera=workspace.CurrentCamera
        local head=data.Character:FindFirstChild("Head")
        local human=data.Character:FindFirstChildOfClass("Humanoid")
        if kind=="watch" and camera and human then
            watching=data
            camera.CameraSubject=human
        elseif kind=="flick" and camera and head then
            restore()
            camera.CFrame=CFrame.lookAt(camera.CFrame.Position,head.Position)
        else status.Text="Цель вне зоны загрузки" end
    end
    render()
end)
local key=input.InputBegan:Connect(function(i,used)
    if not used and i.KeyCode==Enum.KeyCode.RightShift then toggle() end
end)
local left=players.PlayerRemoving:Connect(function(p)
    clean(p)
    if p==watching then restore() end
end)
gui.Destroying:Connect(function() key:Disconnect() left:Disconnect() restore() for p in pairs(marks) do clean(p) end end)
