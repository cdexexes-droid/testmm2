-- LocalScript в StarterPlayerScripts. Только для тестов Studio.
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
label(root,22,10,170,42,"ORBIT   /   LAB",mint,21)
label(root,200,12,270,40,"СЕССИЯ     •     STUDIO",gray,13)
local score=label(root,376,12,118,40,"",gold,14)
local Players=game:GetService("Players")
local me=Players.LocalPlayer
local list=box("ScrollingFrame",root,16,62,282,336,card,12)
list.ScrollBarThickness=4
list.CanvasSize=UDim2.fromOffset(0,0)
local title=label(root,316,62,272,32,"Выбери участника",white,17)
title.TextTruncate=Enum.TextTruncate.AtEnd
local detail=label(root,316,96,274,28,"",gray,13)
local status=label(root,18,408,580,36,"",mint,13)
local selected,watch,mark,weapon,hat,hidden=nil,false,false,0,false,false
local rows={}
local redraw
local function roster(leaving)
    for _,b in ipairs(rows) do b:Destroy() end
    rows={}
    local people=Players:GetPlayers()
    table.sort(people,function(a,b) return a.Name:lower()<b.Name:lower() end)
    for _,p in ipairs(people) do
        if p~=leaving then
            local row=button(list,8,8+#rows*45,258,39,"",function()
                selected=p watch=false mark=false redraw()
            end)
            row.Text=(p==me and "Ты   " or "").."@"..p.Name
            row.BackgroundColor3=p==selected and C(31,93,91) or dark
            table.insert(rows,row)
        end
    end
    list.CanvasSize=UDim2.fromOffset(0,16+#rows*45)
    score.Text="В игре   "..#rows
end
local hl=new("Highlight",workspace,{FillColor=mint,OutlineColor=white,FillTransparency=.72,
    DepthMode=Enum.HighlightDepthMode.Occluded,Enabled=false})
local buttons={}
local function option(i,name,click)
    buttons[i]=button(root,314,132+(i-1)*45,278,39,name,function() click() redraw() end)
end
option(1,"",function() watch=selected~=nil and selected~=me and not watch end)
option(2,"",function() mark=selected~=nil and not mark end)
option(3,"",function() weapon=(weapon+1)%3 end)
option(4,"",function() hat=not hat end)
option(5,"",function() hidden=not hidden end)
local function reset()
    selected,watch,mark,weapon,hat,hidden=nil,false,false,0,false,false
end
option(6,"Сбросить эффекты",reset)
local cameraOwned=false
local previous
local function syncCamera()
    local cam=workspace.CurrentCamera
    if not cam then return end
    local ch=selected and selected.Character
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    if watch and hum then
        if not cameraOwned then previous=cam.CameraSubject end
        cameraOwned=true
        cam.CameraSubject=hum
    elseif cameraOwned then
        local own=me.Character and me.Character:FindFirstChildOfClass("Humanoid")
        local restore=previous and previous.Parent and previous or own
        if restore then cam.CameraSubject=restore cameraOwned=false end
    end
end
redraw=function(leaving)
    roster(leaving)
    title.Text=selected and selected.DisplayName or "Выбери участника"
    buttons[1].Text=watch and "Вернуть камеру" or "Наблюдать"
    buttons[2].Text=mark and "Убрать контур" or "Подсветить видимую модель"
    buttons[3].Text="Муляж   /   "..({"нет","пистолет","нож"})[weapon+1]
    buttons[4].Text=hat and "Снять шляпу XXL" or "Шляпа XXL"
    buttons[5].Text=hidden and "Показать себя" or "Скрыть себя локально"
    for i,active in ipairs({watch,mark,weapon>0,hat,hidden}) do
        buttons[i].BackgroundColor3=active and C(31,93,91) or card
    end
    status.Text=watch and "Камера участника   •   Персонаж остаётся на месте" or "STUDIO   /   Эффекты видны только тебе"
    syncCamera()
end
local launch
local function toggle()
    root.Visible=not root.Visible
    launch.Visible=not root.Visible
end
launch=button(gui,14,14,120,38,"ORBIT LAB",toggle)
launch.Visible=false
button(root,508,12,86,38,"Скрыть",toggle)
local hooks={}
local function on(signal,fn) table.insert(hooks,signal:Connect(fn)) end
on(User.InputBegan,function(k,used)
    if not used and k.KeyCode==Enum.KeyCode.RightShift then toggle() end
end)
on(Players.PlayerAdded,function() redraw() end)
on(Players.PlayerRemoving,function(p)
    if selected==p then selected=nil watch=false mark=false end
    redraw(p)
end)
local pieces={}
local function prop(kind,size,offset,color)
    local p=new("Part",nil,{Size=size,Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,
        CastShadow=false,Color=color,Material=Enum.Material.SmoothPlastic})
    table.insert(pieces,{part=p,kind=kind,offset=offset})
end
prop(1,V(.52,.55,2.1),CF(0,-.05,-.8),gold)
prop(1,V(.45,.95,.5),CF(0,-.4,-.15),dark)
prop(2,V(.22,1.9,.45),CF(0,.82,-.42),ice)
prop(2,V(.75,.2,.7),CF(0,.05,-.42),gold)
prop(3,V(4,.22,4),CF(0,.7,0),pink)
prop(3,V(2,1.3,2),CF(0,1.45,0),pink)
local saved={}
local function restoreParts()
    for p,v in pairs(saved) do
        if p.Parent then p.LocalTransparencyModifier=v end
        saved[p]=nil
    end
end
local elapsed=0
local function frame(dt)
    local ch=me.Character
    local hand=ch and (ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm"))
    local head=ch and ch:FindFirstChild("Head")
    for _,item in ipairs(pieces) do
        local base=hand
        if item.kind==3 then base=head end
        if base and not hidden and (item.kind==weapon or (item.kind==3 and hat)) then
            item.part.CFrame=base.CFrame*item.offset
            item.part.Parent=workspace.CurrentCamera
        else item.part.Parent=nil end
    end
    if hidden and ch then
        for _,p in ipairs(ch:GetDescendants()) do
            if p:IsA("BasePart") or p:IsA("Decal") then
                if saved[p]==nil then saved[p]=p.LocalTransparencyModifier end
                p.LocalTransparencyModifier=1
            end
        end
    elseif next(saved) then restoreParts() end
    elapsed=elapsed+dt
    if elapsed<.25 then return end
    elapsed=0
    local model=selected and selected.Character
    hl.Adornee=model
    hl.Enabled=mark and model~=nil
    detail.Text=selected and (model and "Персонаж загружен" or "Ожидание персонажа") or "Список обновляется автоматически"
    syncCamera()
end
on(me.CharacterRemoving,function() restoreParts() end)
redraw()
Run:BindToRenderStep("OrbitLabLocal",Enum.RenderPriority.Camera.Value+1,frame)
gui.Destroying:Connect(function()
    Run:UnbindFromRenderStep("OrbitLabLocal")
    for _,c in ipairs(hooks) do c:Disconnect() end
    reset() syncCamera() restoreParts() hl:Destroy()
    for _,item in ipairs(pieces) do item.part:Destroy() end
end)
