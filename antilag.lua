local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

pcall(function()
	settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)

-- Lighting
Lighting.GlobalShadows = false
Lighting.FogEnd = 9e9
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(150, 150, 150)
Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 150)

-- Remove existing sky/effects
for _, v in ipairs(Lighting:GetChildren()) do
	if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Sky") then
		v:Destroy()
	end
end

-- Gray sky (an Atmosphere tints the sky, no textures needed)
local atmo = Instance.new("Atmosphere")
atmo.Color = Color3.fromRGB(160, 160, 160)
atmo.Decay = Color3.fromRGB(160, 160, 160)
atmo.Density = 0.35
atmo.Offset = 0
atmo.Glare = 0
atmo.Haze = 0
atmo.Parent = Lighting

-- Hide sun, moon, stars
local sky = Instance.new("Sky")
sky.StarCount = 0
sky.SunTextureId = ""
sky.MoonTextureId = ""
sky.Parent = Lighting

-- Terrain
local Terrain = Workspace:FindFirstChildOfClass("Terrain")
if Terrain then
	Terrain.WaterWaveSize = 0
	Terrain.WaterWaveSpeed = 0
	Terrain.WaterReflectance = 0
	Terrain.WaterTransparency = 1
	pcall(function()
		local clouds = Terrain:FindFirstChildOfClass("Clouds")
		if clouds then clouds.Enabled = false end
	end)
end

local function optimize(obj)
	if obj:IsA("BasePart") then
		obj.CastShadow = false
		obj.Reflectance = 0
		obj.Material = Enum.Material.SmoothPlastic
	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		obj.Transparency = 1
	elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke")
		or obj:IsA("Fire") or obj:IsA("Sparkles") then
		obj.Enabled = false
	end
end

task.spawn(function()
	local count = 0
	for _, obj in ipairs(Workspace:GetDescendants()) do
		optimize(obj)
		count += 1
		if count % 300 == 0 then task.wait() end
	end
end)

Workspace.DescendantAdded:Connect(optimize)
