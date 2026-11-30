-- Purple HUB v1.0.2 | LocalScript for StarterPlayerScripts
-- Native Roblox Studio UI. Optional camera assist for tagged training targets.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Run = game:GetService("RunService")
local Tags = game:GetService("CollectionService")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("PurpleHub")
if old then old:Destroy() end
local purple = Color3.fromRGB(145,65,245)
local dark = Color3.fromRGB(19,17,26)
local panel = Color3.fromRGB(31,27,42)
local white = Color3.fromRGB(240,235,255)
local settings = {Enabled=false, Head=true, Walls=true, FOV=250, ShowFOV=false, Strength=0.35, Range=100, Hold=true, Thickness=2}
local function make(kind,parent,props)
 local obj=Instance.new(kind)
 for k,v in pairs(props or {}) do obj[k]=v end
 if obj:IsA("GuiObject") and parent:IsA("GuiObject") and not (props and props.ZIndex) then
  obj.ZIndex=parent.ZIndex+1
 end
 obj.Parent=parent
 return obj
end
local function round(obj,r)
 make("UICorner",obj,{CornerRadius=UDim.new(0,r or 10)})
end
local function text(parent,value,pos,size,n)
 return make("TextLabel",parent,{Text=value,Position=pos,Size=size,BackgroundTransparency=1,TextColor3=white,Font=Enum.Font.Gotham,TextSize=n or 14,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(parent,value,pos,size,fn)
 local b=make("TextButton",parent,{Text=value,Position=pos,Size=size,BackgroundColor3=panel,TextColor3=white,Font=Enum.Font.GothamBold,TextSize=14,AutoButtonColor=true})
 round(b,8)
 b.Activated:Connect(fn)
 return b
end
local gui=make("ScreenGui",pg,{Name="PurpleHub",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local root=make("Frame",gui,{Size=UDim2.fromScale(.76,.72),Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=dark,ClipsDescendants=true})
round(root,14)
make("UISizeConstraint",root,{MaxSize=Vector2.new(900,600)})
make("UIStroke",root,{Color=purple,Thickness=2})
local header=text(root,"PURPLE HUB  /  v1.0.2",UDim2.fromOffset(20,0),UDim2.new(1,-120,0,56),22)
header.Font=Enum.Font.GothamBold
header.Active=true
local dragStart, startPosition, dragTouch
header.InputBegan:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
  dragStart=input.Position; startPosition=root.Position; dragTouch=input
 end
end)
local dragMove=UIS.InputChanged:Connect(function(input)
 if dragStart and (input.UserInputType==Enum.UserInputType.MouseMovement or input==dragTouch) then
  local delta=input.Position-dragStart
  root.Position=UDim2.new(startPosition.X.Scale,startPosition.X.Offset+delta.X,startPosition.Y.Scale,startPosition.Y.Offset+delta.Y)
 end
end)
local dragEnd=UIS.InputEnded:Connect(function(input)
 if input==dragTouch or input.UserInputType==Enum.UserInputType.MouseButton1 then dragStart=nil; dragTouch=nil end
end)
gui.Destroying:Connect(function() dragMove:Disconnect(); dragEnd:Disconnect() end)
local minimized=false
button(root,"—",UDim2.new(1,-88,0,12),UDim2.fromOffset(34,32),function() minimized=not minimized; root.Size=minimized and UDim2.fromOffset(330,56) or UDim2.fromScale(.76,.72); for _,child in ipairs(root:GetChildren()) do if child:IsA("ScrollingFrame") or child:IsA("Frame") then if minimized then child:SetAttribute("WasVisible",child.Visible); child.Visible=false else child.Visible=child:GetAttribute("WasVisible")==true end end end end)
button(root,"×",UDim2.new(1,-46,0,12),UDim2.fromOffset(34,32),function() root.Visible=false end)
local side=make("Frame",root,{Position=UDim2.fromOffset(12,62),Size=UDim2.new(0,132,1,-74),BackgroundColor3=panel})
round(side)
local pages={}
local tabs={}
local function selectPage(name)
 for k,p in pairs(pages) do p.Visible=k==name end
 for k,b in pairs(tabs) do b.BackgroundColor3=k==name and purple or panel end
end
for i,name in ipairs({"Assist","Visuals","Config"}) do
 local p=make("ScrollingFrame",root,{Position=UDim2.fromOffset(156,62),Size=UDim2.new(1,-168,1,-74),BackgroundColor3=panel,BorderSizePixel=0,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=4,ScrollBarImageColor3=purple,Visible=false})
 round(p)
 make("UIPadding",p,{PaddingTop=UDim.new(0,12),PaddingBottom=UDim.new(0,12),PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)})
 make("UIListLayout",p,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
 pages[name]=p
 tabs[name]=button(side,name,UDim2.fromOffset(8,8+(i-1)*46),UDim2.new(1,-16,0,38),function() selectPage(name) end)
end
local refresh={}
local function row(page,label,height)
 local f=make("Frame",pages[page],{Size=UDim2.new(1,-4,0,height or 44),BackgroundColor3=dark})
 round(f,8)
 text(f,label,UDim2.fromOffset(12,0),UDim2.new(1,-100,0,40))
 return f
end
local function toggle(page,label,key)
 local f=row(page,label)
 local b
 local function update()
 b.Text=settings[key] and "ON" or "OFF"
 b.BackgroundColor3=settings[key] and purple or panel
 end
 b=button(f,"",UDim2.new(1,-70,0,7),UDim2.fromOffset(58,30),function() settings[key]=not settings[key]; update() end)
 table.insert(refresh,update)
 update()
end
local function slider(page,label,key,min,max,step)
 local f=row(page,label,70)
 local value=text(f,"",UDim2.new(1,-90,0,0),UDim2.fromOffset(78,40))
 value.TextXAlignment=Enum.TextXAlignment.Right
 local track=make("TextButton",f,{Text="",Position=UDim2.fromOffset(12,45),Size=UDim2.new(1,-24,0,10),BackgroundColor3=panel,AutoButtonColor=false})
 round(track)
 local fill=make("Frame",track,{BackgroundColor3=purple,Size=UDim2.fromScale(0,1),BorderSizePixel=0})
 round(fill)
 fill.Active=false
 fill.Interactable=false
 local function update()
 value.Text=string.format("%.2f",settings[key])
 fill.Size=UDim2.fromScale((settings[key]-min)/(max-min),1)
 end
 local dragging=false
 local function move(x)
 local a=math.clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)
 settings[key]=math.clamp(math.round((min+a*(max-min))/step)*step,min,max)
 update()
 end
 track.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true; move(i.Position.X) end end)
 UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then move(i.Position.X) end end)
 UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
 table.insert(refresh,update)
 update()
end
toggle("Assist","Ativar assistencia de treino","Enabled")
toggle("Assist","Priorizar cabeca","Head")
toggle("Assist","Verificar obstaculos","Walls")
toggle("Assist","Segurar mouse direito","Hold")
slider("Assist","Intensidade","Strength",0,1,.05)
slider("Assist","Alcance (studs)","Range",10,300,10)
toggle("Visuals","Mostrar circulo FOV","ShowFOV")
slider("Visuals","Raio FOV (px)","FOV",30,500,10)
slider("Visuals","Espessura","Thickness",1,5,1)
local info=row("Config","Insert: abrir / fechar menu",44)
local defaults=table.clone(settings)
local reset=row("Config","Restaurar configuracoes")
button(reset,"Reset",UDim2.new(1,-82,0,7),UDim2.fromOffset(70,30),function()
 for k,v in pairs(defaults) do settings[k]=v end
 for _,fn in ipairs(refresh) do fn() end
end)
selectPage("Assist")
local circle=make("Frame",gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),BackgroundTransparency=1,Visible=false})
circle.Active=false
circle.Interactable=false
circle.ZIndex=1
root.ZIndex=1
-- Keep the optional FOV behind the menu by using a separate sibling layer.
circle.ZIndex=1
root.ZIndex=2
round(circle,999)
local stroke=make("UIStroke",circle,{Color=purple,Thickness=2})
UIS.InputBegan:Connect(function(i,processed)
 if not processed and i.KeyCode==Enum.KeyCode.Insert then root.Visible=not root.Visible end
end)
-- Only developer-tagged training NPCs are valid targets, never player characters.
local bindName="PurpleHubTraining_"..player.UserId
Run:BindToRenderStep(bindName,Enum.RenderPriority.Camera.Value+1,function(dt)
 local camera=workspace.CurrentCamera
 if not camera then return end
 circle.Visible=settings.ShowFOV
 circle.Size=UDim2.fromOffset(settings.FOV*2,settings.FOV*2)
 stroke.Thickness=settings.Thickness
 if not settings.Enabled or root.Visible or (settings.Hold and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)) then return end
 local best,bestDist=nil,settings.FOV
 for _,model in ipairs(Tags:GetTagged("PurpleTrainingTarget")) do
 if model:IsA("Model") and model:IsDescendantOf(workspace) and not Players:GetPlayerFromCharacter(model) then
 local hum=model:FindFirstChildOfClass("Humanoid")
 local part=model:FindFirstChild(settings.Head and "Head" or "HumanoidRootPart")
 if hum and hum.Health>0 and part and part:IsA("BasePart") then
 local delta=part.Position-camera.CFrame.Position
 local screen,visible=camera:WorldToViewportPoint(part.Position)
 local distance=(Vector2.new(screen.X,screen.Y)-camera.ViewportSize/2).Magnitude
 if visible and delta.Magnitude<=settings.Range and distance<bestDist then
 local clear=true
 if settings.Walls then
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances=player.Character and {player.Character} or {}
 local hit=workspace:Raycast(camera.CFrame.Position,delta,params)
 clear=not hit or hit.Instance:IsDescendantOf(model)
 end
 if clear then best=part; bestDist=distance end
 end
 end
 end
 end
 if best then
 local alpha=1-(1-settings.Strength)^(dt*60)
 camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(camera.CFrame.Position,best.Position),alpha)
 end
end)
gui.Destroying:Connect(function() Run:UnbindFromRenderStep(bindName) end)
