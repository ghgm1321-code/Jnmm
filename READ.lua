-- NINJA V8 V2 N8 - Bản gọn
local P=game:GetService("Players")
local LP=P.LocalPlayer
local RS=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local CG=game:GetService("CoreGui")
local WS=game:GetService("Workspace")
local LT=game:GetService("Lighting")

local S={ESP=true,HL=true,TR=true,NC=false,FL=false,FC=false,FB=false,TM=true,FR=true,SPD=50,MAX=2000,FOV=70,MENU=true}
local E={} local H={} local T={}
local NC,FC,FV,FG,FCAM,OC
local GUI,FRAME,BTN,DBG,DRAG,OFF
local FPSC,FPST,FPS=0,tick(),0

local function Friend(p) return LP:IsFriendsWith(p.UserId) end
local function Team(p) return p.Team and LP.Team and p.Team==LP.Team end
local function Show(p)
  if p==LP then return false end
  if not S.TM and Team(p) then return false end
  if not S.FR and Friend(p) then return false end
  return true
end

local function MkHL(p,c)
  if H[p] then H[p]:Destroy() end
  if not c then return end
  local h=Instance.new("Highlight")
  h.Adornee=c h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
  h.FillTransparency=0.75 h.OutlineSize=2
  if Team(p) then h.FillColor=Color3.new(0,1,0) h.OutlineColor=Color3.new(0,0.8,0)
  elseif Friend(p) then h.FillColor=Color3.new(0,0.6,1) h.OutlineColor=Color3.new(0,0.4,1)
  else h.FillColor=Color3.new(1,0,0) h.OutlineColor=Color3.new(1,0.2,0.2) end
  h.Parent=CG H[p]=h
end

local function MkESP(p)
  if not Show(p) or E[p] then return end
  local c=p.Character if not c then return end
  local hrp=c:FindFirstChild("HumanoidRootPart") if not hrp then return end
  local bb=Instance.new("BillboardGui")
  bb.Size=UDim2.new(0,200,0,70) bb.StudsOffset=Vector3.new(0,3.5,0)
  bb.AlwaysOnTop=true bb.Adornee=hrp bb.Parent=CG
  local nl=Instance.new("TextLabel")
  nl.Size=UDim2.new(1,0,0.35,0) nl.BackgroundTransparency=1
  nl.TextColor3=Color3.new(1,1,0) nl.TextStrokeTransparency=0
  nl.Text=p.Name nl.TextScaled=true nl.Font=Enum.Font.SourceSansBold nl.Parent=bb
  local hb=Instance.new("Frame")
  hb.Size=UDim2.new(1,0,0.15,0) hb.Position=UDim2.new(0,0,0.55,0)
  hb.BackgroundColor3=Color3.new(0.15,0.15,0.15) hb.BorderSizePixel=0 hb.Parent=bb
  local hf=Instance.new("Frame")
  hf.Size=UDim2.new(1,0,1,0) hf.BackgroundColor3=Color3.new(0,1,0)
  hf.BorderSizePixel=0 hf.Parent=hb
  local dl=Instance.new("TextLabel")
  dl.Size=UDim2.new(1,0,0.3,0) dl.Position=UDim2.new(0,0,0.7,0)
  dl.BackgroundTransparency=1 dl.TextColor3=Color3.new(1,0.3,0.3)
  dl.TextStrokeTransparency=0 dl.Text="0" dl.TextScaled=true
  dl.Font=Enum.Font.SourceSans dl.Parent=bb
  E[p]={BB=bb,NL=nl,HF=hf,DL=dl,C=c}
  if S.HL then MkHL(p,c) end
end

local function RmESP(p)
  if E[p] then E[p].BB:Destroy() E[p]=nil end
  if H[p] then H[p]:Destroy() H[p]=nil end
  if T[p] then T[p]:Destroy() T[p]=nil end
end

local function UpESP()
  local lhrp=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  local cam=WS.CurrentCamera local vp=cam.ViewportSize
  for p,d in pairs(E) do
    if not p.Parent or not d.C or not d.C.Parent then RmESP(p) continue end
    local hrp=d.C:FindFirstChild("HumanoidRootPart")
    local hum=d.C:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then RmESP(p) continue end
    local dist=lhrp and (hrp.Position-lhrp.Position).Magnitude or 0
    local vis=S.ESP and Show(p) and dist<=S.MAX
    d.BB.Enabled=vis
    if vis then
      d.DL.Text=math.floor(dist).."m"
      local pct=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
      d.HF.Size=UDim2.new(pct,0,1,0)
      d.HF.BackgroundColor3=pct>0.6 and Color3.new(0,1,0) or pct>0.3 and Color3.new(1,0.8,0) or Color3.new(1,0,0)
    end
    if H[p] then H[p].Enabled=S.HL and vis end
    if S.TR and vis then
      local sp,on=cam:WorldToViewportPoint(hrp.Position)
      if not T[p] then
        local l=Instance.new("Frame") l.BackgroundColor3=Color3.new(1,0,0)
        l.BorderSizePixel=0 l.AnchorPoint=Vector2.new(0.5,1) l.Parent=GUI T[p]=l
      end
      local l=T[p]
      local o=Vector2.new(vp.X/2,vp.Y) local tg=Vector2.new(sp.X,sp.Y)
      local dl=tg-o local len=dl.Magnitude
      l.Position=UDim2.fromOffset(o.X,o.Y)
      l.Size=UDim2.fromOffset(2,len)
      l.Rotation=math.deg(math.atan2(dl.Y,dl.X))-90
      l.Visible=on
    elseif T[p] then T[p].Visible=false end
  end
end

local function TglNC(st)
  S.NC=st
  if NC then NC:Disconnect() NC=nil end
  if st then
    NC=RS.Stepped:Connect(function()
      if LP.Character then
        for _,v in pairs(LP.Character:GetDescendants()) do
          if v:IsA("BasePart") then v.CanCollide=false end
        end
      end
    end)
  elseif LP.Character then
    for _,v in pairs(LP.Character:GetDescendants()) do
      if v:IsA("BasePart") then v.CanCollide=true end
    end
  end
end

local function TglFL(st)
  S.FL=st
  if FC then FC:Disconnect() FC=nil end
  if FV then FV:Destroy() FV=nil end
  if FG then FG:Destroy() FG=nil end
  if not st then return end
  local c=LP.Character if not c then return end
  local hrp=c:FindFirstChild("HumanoidRootPart") if not hrp then return end
  FV=Instance.new("BodyVelocity") FV.MaxForce=Vector3.new(1e5,1e5,1e5)
  FV.Velocity=Vector3.zero FV.Parent=hrp
  FG=Instance.new("BodyGyro") FG.MaxTorque=Vector3.new(1e5,1e5,1e5)
  FG.P=1e4 FG.D=500 FG.Parent=hrp
  FC=RS.RenderStepped:Connect(function()
    if not S.FL then return end
    local cam=WS.CurrentCamera local d=Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then d+=cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then d-=cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then d-=cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then d+=cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then d+=Vector3.new(0,1,0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then d-=Vector3.new(0,1,0) end
    if d.Magnitude>0 then d=d.Unit*S.SPD end
    if FV and FV.Parent then FV.Velocity=d end
    if FG and FG.Parent then FG.CFrame=cam.CFrame end
  end)
end

local function TglFC(st)
  S.FC=st
  if FCAM then FCAM:Disconnect() FCAM=nil end
  local cam=WS.CurrentCamera
  if st then
    OC=cam.CameraSubject
    cam.CameraType=Enum.CameraType.Scriptable
    local cf=cam.CFrame
    FCAM=RS.RenderStepped:Connect(function()
      local m=Vector3.zero
      if UIS:IsKeyDown(Enum.KeyCode.W) then m+=cf.LookVector end
      if UIS:IsKeyDown(Enum.KeyCode.S) then m-=cf.LookVector end
      if UIS:IsKeyDown(Enum.KeyCode.A) then m-=cf.RightVector end
      if UIS:IsKeyDown(Enum.KeyCode.D) then m+=cf.RightVector end
      if UIS:IsKeyDown(Enum.KeyCode.E) then m+=Vector3.new(0,1,0) end
      if UIS:IsKeyDown(Enum.KeyCode.Q) then m-=Vector3.new(0,1,0) end
      if m.Magnitude>0 then cf=cf+m.Unit*60/60 end
      cam.CFrame=cf
    end)
  else
    cam.CameraType=Enum.CameraType.Custom
    if OC then cam.CameraSubject=OC end
  end
end

local function TglFB(st)
  S.FB=st
  LT.FogEnd=st and 1e5 or 1000
  LT.FogStart=st and 1e5 or 0
  LT.Brightness=st and 2 or 1
  LT.GlobalShadows=not st
end

local function MkMenu()
  if GUI then GUI:Destroy() end
  E={} H={} T={}
  GUI=Instance.new("ScreenGui")
  GUI.Name="NinjaV8V2N8" GUI.ResetOnSpawn=false
  GUI.ZIndexBehavior=Enum.ZIndexBehavior.Sibling GUI.Parent=CG

  BTN=Instance.new("TextButton")
  BTN.Size=UDim2.new(0,60,0,60) BTN.Position=UDim2.new(0,20,0,20)
  BTN.BackgroundColor3=Color3.new(0,0,0) BTN.Text="T"
  BTN.TextColor3=Color3.new(0,1,1) BTN.TextScaled=true
  BTN.Font=Enum.Font.SourceSansBold BTN.Parent=GUI
  local c=Instance.new("UICorner") c.CornerRadius=UDim.new(1,0) c.Parent=BTN
  local s=Instance.new("UIStroke") s.Color=Color3.new(0,1,1) s.Thickness=2 s.Parent=BTN

  FRAME=Instance.new("Frame")
  FRAME.Size=UDim2.new(0,280,0,420) FRAME.Position=UDim2.new(0,90,0,20)
  FRAME.BackgroundColor3=Color3.new(0,0,0) FRAME.BorderSizePixel=0
  FRAME.Visible=S.MENU FRAME.Active=true FRAME.Parent=GUI
  local fc=Instance.new("UICorner") fc.CornerRadius=UDim.new(0,10) fc.Parent=FRAME
  local fs=Instance.new("UIStroke") fs.Color=Color3.new(0,1,1) fs.Thickness=2 fs.Parent=FRAME

  local tl=Instance.new("TextLabel")
  tl.Size=UDim2.new(1,0,0,32) tl.BackgroundColor3=Color3.new(0,1,1)
  tl.BackgroundTransparency=0.85 tl.BorderSizePixel=0
  tl.Text="NINJA V8 V2 N8" tl.TextColor3=Color3.new(0,1,1)
  tl.TextScaled=true tl.Font=Enum.Font.SourceSansBold tl.Parent=FRAME

  DBG=Instance.new("TextLabel")
  DBG.Size=UDim2.new(1,-20,0,18) DBG.Position=UDim2.new(0,10,1,-22)
  DBG.BackgroundTransparency=1 DBG.TextColor3=Color3.new(0,1,0)
  DBG.TextScaled=true DBG.Font=Enum.Font.Code DBG.Text="FPS:0" DBG.Parent=FRAME

  local function Tog(txt,y,cb)
    local b=Instance.new("TextButton")
    b.Size=UDim2.new(1,-20,0,28) b.Position=UDim2.new(0,10,0,y)
    b.BackgroundColor3=Color3.new(0.08,0.08,0.08) b.BorderSizePixel=0
    b.Text=txt b.TextColor3=Color3.new(1,1,1) b.TextScaled=true
    b.Font=Enum.Font.SourceSans b.Parent=FRAME
    local cc=Instance.new("UICorner") cc.CornerRadius=UDim.new(0,5) cc.Parent=b
    local ss=Instance.new("UIStroke") ss.Color=Color3.new(0,1,1) ss.Thickness=1 ss.Parent=b
    b.MouseButton1Click:Connect(function() cb(b) end)
  end

  local function Slider(lbl,y,mn,mx,dv,cb)
    local ct=Instance.new("Frame")
    ct.Size=UDim2.new(1,-20,0,36) ct.Position=UDim2.new(0,10,0,y)
    ct.BackgroundTransparency=1 ct.Parent=FRAME
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,0,0,14) l.BackgroundTransparency=1
    l.Text=lbl..": "..dv l.TextColor3=Color3.new(0,1,1)
    l.TextScaled=true l.Font=Enum.Font.SourceSans l.Parent=ct
    local bar=Instance.new("Frame")
    bar.Size=UDim2.new(1,0,0,8) bar.Position=UDim2.new(0,0,0,18)
    bar.BackgroundColor3=Color3.new(0.15,0.15,0.15) bar.BorderSizePixel=0 bar.Parent=ct
    local fl=Instance.new("Frame")
    fl.Size=UDim2.new((dv-mn)/(mx-mn),0,1,0) fl.BackgroundColor3=Color3.new(0,1,1)
    fl.BorderSizePixel=0 fl.Parent=bar
    local bt=Instance.new("TextButton")
    bt.Size=UDim2.new(1,0,1,0) bt.BackgroundTransparency=1 bt.Text="" bt.Parent=bar
    bt.InputBegan:Connect(function(inp)
      if inp.UserInputType~=Enum.UserInputType.MouseButton1 then return end
      local cn
      cn=UIS.InputChanged:Connect(function(mv)
        if mv.UserInputType==Enum.UserInputType.MouseMovement then
          local p=math.clamp((mv.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
          local v=math.floor(mn+(mx-mn)*p)
          fl.Size=UDim2.new(p,0,1,0) l.Text=lbl..": "..v cb(v)
        end
      end)
      UIS.InputEnded:Connect(function(e)
        if e.UserInputType==Enum.UserInputType.MouseButton1 and cn then cn:Disconnect() end
      end)
    end)
  end

  Tog("ESP: BẬT",38,function(b) S.ESP=not S.ESP b.Text="ESP: "..(S.ESP and "BẬT" or "TẮT")
    if not S.ESP then for p in pairs(E) do RmESP(p) end
    else for _,p in pairs(P:GetPlayers()) do MkESP(p) end end end)
  Tog("HIGHLIGHT: BẬT",70,function(b) S.HL=not S.HL b.Text="HIGHLIGHT: "..(S.HL and "BẬT" or "TẮT")
    for _,h in pairs(H) do h.Enabled=S.HL end end)
  Tog("TRACER: BẬT",102,function(b) S.TR=not S.TR b.Text="TRACER: "..(S.TR and "BẬT" or "TẮT")
    for _,l in pairs(T) do l.Visible=S.TR end end)
  Tog("NOCLIP: TẮT",134,function(b) TglNC(not S.NC) b.Text="NOCLIP: "..(S.NC and "BẬT" or "TẮT") end)
  Tog("FLY: TẮT",166,function(b) TglFL(not S.FL) b.Text="FLY: "..(S.FL and "BẬT" or "TẮT") end)
  Tog("FREECAM: TẮT",198,function(b) TglFC(not S.FC) b.Text="FREECAM: "..(S.FC and "BẬT" or "TẮT") end)
  Tog("FULLBRIGHT: TẮT",230,function(b) TglFB(not S.FB) b.Text="FULLBRIGHT: "..(S.FB and "BẬT" or "TẮT") end)
  Tog("TEAM: HIỆN",262,function(b) S.TM=not S.TM b.Text="TEAM: "..(S.TM and "HIỆN" or "ẨN") end)
  Tog("FRIEND: HIỆN",294,function(b) S.FR=not S.FR b.Text="FRIEND: "..(S.FR and "HIỆN" or "ẨN") end)

  Slider("FLY SPEED",326,16,200,S.SPD,function(v) S.SPD=v end)
  Slider("MAX DIST",364,100,5000,S.MAX,function(v) S.MAX=v end)
  Slider("FOV",402,70,120,S.FOV,function(v) S.FOV=v WS.CurrentCamera.FieldOfView=v end)

  local pn=Instance.new("TextButton")
  pn.Size=UDim2.new(1,-20,0,28) pn.Position=UDim2.new(0,10,0,442)
  pn.BackgroundColor3=Color3.new(0.4,0,0) pn.BorderSizePixel=0
  pn.Text="PANIC / RESET" pn.TextColor3=Color3.new(1,1,1)
  pn.TextScaled=true pn.Font=Enum.Font.SourceSansBold pn.Parent=FRAME
  local pc=Instance.new("UICorner") pc.CornerRadius=UDim.new(0,5) pc.Parent=pn
  pn.MouseButton1Click:Connect(function()
    TglNC(false) TglFL(false) TglFC(false) TglFB(false)
    S.ESP=false S.HL=false S.TR=false
    for p in pairs(E) do RmESP(p) end
    FRAME.Visible=false S.MENU=false
  end)

  tl.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then
      DRAG=true OFF=i.Position-FRAME.AbsolutePosition
    end
  end)
  UIS.InputChanged:Connect(function(i)
    if DRAG and i.UserInputType==Enum.UserInputType.MouseMovement then
      FRAME.Position=UDim2.fromOffset(i.Position.X-OFF.X,i.Position.Y-OFF.Y)
    end
  end)
  UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then DRAG=false end
  end)

  BTN.MouseButton1Click:Connect(function()
    S.MENU=not S.MENU FRAME.Visible=S.MENU
  end)
  UIS.InputBegan:Connect(function(i,gp)
    if gp then return end
    if i.KeyCode==Enum.KeyCode.RightShift then
      S.MENU=not S.MENU FRAME.Visible=S.MENU
    end
  end)
end

MkMenu()
for _,p in pairs(P:GetPlayers()) do if p~=LP then MkESP(p) end end
P.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(function() task.wait(0.5) if S.ESP then MkESP(p) end end) end)
P.PlayerRemoving:Connect(function(p) RmESP(p) end)
LP.CharacterAdded:Connect(function(c) task.wait(0.3) if S.NC then TglNC(true) end if S.FL then TglFL(false) TglFL(true) end end)

RS.RenderStepped:Connect(function()
  if S.ESP then UpESP() end
  FPSC+=1
  if tick()-FPST>=1 then
    FPS=FPSC FPSC=0 FPST=tick()
    if DBG and DBG.Parent then
      local n=0 for _ in pairs(E) do n+=1 end
      DBG.Text="FPS:"..FPS.." | ESP:"..n
    end
  end
end)

print("[NINJA V8 V2 N8] OK. Nhấn T hoặc RightShift.")
