local WindUI = loadstring(game:HttpGet(
    "https://github.com"
))()
local Window = WindUI:CreateWindow({
Title = "Tase Hub",
Author = "by banibacks"
})

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Aimbot = false
local AimFOV = 150
local ESP = false
local Tracers = false
local NameTags = false
local SpeedValue = 16
local InfJump = false
local TeamCheck = false

-- HITBOX SETTINGS (ENGLISH)
local HitboxesEnabled = false
local HitboxSize = 15

-- NEW SETTINGS
local Fly = false
local FlySpeed = 120
local FlyVerticalSpeed = 80
local SkeletonESP = false

local flyVelocity = nil
local SkeletonObjects = {}

local BulletSpeed = 2500
local Prediction = true

local activeTags = {}
local ESPObjects = {}

local function GetTeamColor(player)
if player.Team and player.Team.Name == "Police" then
return Color3.fromRGB(0,120,255)
elseif player.Team and player.Team.Name == "Prisoner" then
return Color3.fromRGB(255,170,0)
elseif player.Team and player.Team.Name == "Criminal" then
return Color3.fromRGB(255,0,0)
end
return Color3.fromRGB(255,255,255)
end

-- NAME TAGS
local function RemoveNameTag(player)
local data = activeTags[player]
if data then
if data.gui then data.gui:Destroy() end
if data.humanoid and data.humanoid.Parent then
data.humanoid.DisplayDistanceType = data.originalDisplayDistanceType
end
activeTags[player] = nil
end
end

local function CreateNameTag(player, character)
RemoveNameTag(player)
local head = character:WaitForChild("Head",10)
local humanoid = character:WaitForChild("Humanoid",10)
if not head or not humanoid then return end

local originalDisplayDistanceType = humanoid.DisplayDistanceType
humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

local gui = Instance.new("BillboardGui")
gui.Name = "CustomNameTag"
gui.Adornee = head
gui.Size = UDim2.fromOffset(110,29)
gui.StudsOffset = Vector3.new(0,2.6,0)
gui.AlwaysOnTop = true
gui.MaxDistance = 0
gui.Parent = head

local frame = Instance.new("Frame")
frame.Size = UDim2.fromScale(1,1)
frame.BackgroundTransparency = 1
frame.BorderSizePixel = 0
frame.Parent = gui

local name = Instance.new("TextLabel")
name.Size = UDim2.new(1,-8,0,17)
name.Position = UDim2.fromOffset(4,1)
name.BackgroundTransparency = 1
name.Text = player.Name
name.TextColor3 = GetTeamColor(player)
name.TextSize = 12
name.Font = Enum.Font.GothamBold
name.TextXAlignment = Enum.TextXAlignment.Center
name.TextTruncate = Enum.TextTruncate.AtEnd
name.TextStrokeTransparency = 0.65
name.Parent = frame

local hpBackground = Instance.new("Frame")
hpBackground.Position = UDim2.fromOffset(4,21)
hpBackground.Size = UDim2.new(1,-8,0,4)
hpBackground.BackgroundColor3 = Color3.fromRGB(55,55,55)
hpBackground.BorderSizePixel = 0
hpBackground.ClipsDescendants = true
hpBackground.Parent = frame

local hpCorner = Instance.new("UICorner")
hpCorner.CornerRadius = UDim.new(1,0)
hpCorner.Parent = hpBackground

local hpFill = Instance.new("Frame")
hpFill.Size = UDim2.fromScale(1,1)
hpFill.BackgroundColor3 = Color3.fromRGB(50,220,100)
hpFill.BorderSizePixel = 0
hpFill.Parent = hpBackground

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(1,0)
fillCorner.Parent = hpFill

local function Update()
if not humanoid.Parent then return end
local percent = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth,1), 0,1)
name.TextColor3 = GetTeamColor(player)
hpFill.Size = UDim2.fromScale(percent,1)

if percent <= 0.25 then
hpFill.BackgroundColor3 = Color3.fromRGB(240,65,65)
elseif percent <= 0.5 then
hpFill.BackgroundColor3 = Color3.fromRGB(240,190,60)
else
hpFill.BackgroundColor3 = Color3.fromRGB(50,220,100)
end
end

local scale = Instance.new("UIScale")
scale.Scale = 1
scale.Parent = frame

activeTags[player] = {
gui = gui,
head = head,
scale = scale,
humanoid = humanoid,
originalDisplayDistanceType = originalDisplayDistanceType,
update = Update
}
Update()
end

-- ESP DRAWINGS
local function CreateESPObjects(player)
if ESPObjects[player] then return end
local box = Drawing.new("Square")
box.Visible = false
box.Color = Color3.fromRGB(255,255,255)
box.Thickness = 1.5
box.Filled = false

local hpBackground = Drawing.new("Square")
hpBackground.Visible = false
hpBackground.Color = Color3.fromRGB(35,35,35)
hpBackground.Filled = true
hpBackground.Thickness = 0

local hpFill = Drawing.new("Square")
hpFill.Visible = false
hpFill.Color = Color3.fromRGB(50,220,100)
hpFill.Filled = true
hpFill.Thickness = 0

local tracer = Drawing.new("Line")
tracer.Visible = false
tracer.Color = Color3.fromRGB(255,255,255)
tracer.Thickness = 1

ESPObjects[player] = {
box = box,
hpBackground = hpBackground,
hpFill = hpFill,
tracer = tracer
}
end

local function HideESP(player)
local data = ESPObjects[player]
if not data then return end
data.box.Visible = false
data.hpBackground.Visible = false
data.hpFill.Visible = false
data.tracer.Visible = false
end

local function RemoveESP(player)
local data = ESPObjects[player]
if not data then return end
for _,drawing in pairs(data) do drawing:Remove() end
ESPObjects[player] = nil
end

-- SKELETON ESP
local R15Bones = {
{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}
}
local R6Bones = {
{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}
}

local function CreateSkeleton(player)
if SkeletonObjects[player] then return end
local lines = {}
for i = 1,14 do
local line = Drawing.new("Line")
line.Visible = false
line.Color = Color3.fromRGB(255,255,255)
line.Thickness = 1.5
lines[i] = line
end
SkeletonObjects[player] = lines
end

local function HideSkeleton(player)
local lines = SkeletonObjects[player]
if not lines then return end
for _,line in pairs(lines) do line.Visible = false end
end

local function RemoveSkeleton(player)
local lines = SkeletonObjects[player]
if not lines then return end
for _,line in pairs(lines) do line:Remove() end
SkeletonObjects[player] = nil
end

local function UpdateSkeleton(player)
if player == LocalPlayer then return end
CreateSkeleton(player)
local character = player.Character
local lines = SkeletonObjects[player]

if not SkeletonESP or not character then
HideSkeleton(player)
return
end

local humanoid = character:FindFirstChildOfClass("Humanoid")
if not humanoid or humanoid.Health <= 0 then
HideSkeleton(player)
return
end

local bones = character:FindFirstChild("UpperTorso") and R15Bones or R6Bones
for i,line in ipairs(lines) do
local bone = bones[i]
if bone then
local partA = character:FindFirstChild(bone[1])
local partB = character:FindFirstChild(bone[2])
if partA and partB then      
    local posA,visibleA = Camera:WorldToViewportPoint(partA.Position)      
    local posB,visibleB = Camera:WorldToViewportPoint(partB.Position)      
    if visibleA and visibleB and posA.Z > 0 and posB.Z > 0 then      
        line.From = Vector2.new(posA.X,posA.Y)      
        line.To = Vector2.new(posB.X,posB.Y)      
        line.Visible = true      
    else      
        line.Visible = false      
    end      
else      
    line.Visible = false      
end
else
line.Visible = false
end
end
end

local function GetScreenBounds(character)
local success,cf,size = pcall(function() return character:GetBoundingBox() end)
if not success then return nil end

local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
local visibleCorners = 0

for x = -1,1,2 do
for y = -1,1,2 do
for z = -1,1,2 do
local offset = Vector3.new(size.X*x/2, size.Y*y/2, size.Z*z/2)
local worldPosition = cf:PointToWorldSpace(offset)
local screenPosition = Camera:WorldToViewportPoint(worldPosition)
if screenPosition.Z > 0 then      
        visibleCorners += 1      
        minX = math.min(minX,screenPosition.X)      
        minY = math.min(minY,screenPosition.Y)      
        maxX = math.max(maxX,screenPosition.X)      
        maxY = math.max(maxY,screenPosition.Y)      
    end      
end
end
end

if visibleCorners == 0 then return nil end
local width, height = maxX-minX, maxY-minY
if width < 2 or height < 2 then return nil end

local viewport = Camera.ViewportSize
if maxX < 0 or minX > viewport.X or maxY < 0 or minY > viewport.Y then return nil end
return minX,minY,width,height
end

local function GetTracerPoint(position)
local viewport = Camera.ViewportSize
local center = Vector2.new(viewport.X/2, viewport.Y/2)
local projected = Camera:WorldToViewportPoint(position)
local point = Vector2.new(projected.X, projected.Y)

if projected.Z <= 0 then point = center-(point-center) end
if projected.Z > 0 and point.X >= 0 and point.X <= viewport.X and point.Y >= 0 and point.Y <= viewport.Y then
return point
end

local direction = point-center
if direction.Magnitude < 0.001 then direction = Vector2.new(0,1) end

local margin = 8
local scaleX, scaleY = math.huge, math.huge
if direction.X > 0 then scaleX = (viewport.X-margin-center.X)/direction.X
elseif direction.X < 0 then scaleX = (margin-center.X)/direction.X end
if direction.Y > 0 then scaleY = (viewport.Y-margin-center.Y)/direction.Y
elseif direction.Y < 0 then scaleY = (margin-center.Y)/direction.Y end

local scale = math.min(scaleX,scaleY)
return center+direction*scale
end

local function UpdateESP(player)
if player == LocalPlayer then return end
CreateESPObjects(player)

local data = ESPObjects[player]
local character = player.Character
    
