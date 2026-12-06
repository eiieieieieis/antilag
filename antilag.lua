-- CONFIG (true/false)
local HIDE_DECALS = false     -- true = hide decals/textures (more FPS, looks worse)
local FLAT_MATERIALS = false  -- true = make parts smooth plastic (more FPS, looks worse)
local GRAY = Color3.fromRGB(150, 150, 150)

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

-- Lighting
Lighting.GlobalShadows = false
Lighting.FogStart = 0
Lighting.FogEnd = 9e9
Lighting.FogColor = GRAY
Lighting.Brightness = 2
Lighting.Ambient = GRAY
Lighting.OutdoorAmbient = GRAY

-- Remove existing sky and post effects
for _, v in ipairs(Lighting:GetChildren()) do
	if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Sky") then
		v:Destroy()
	end
end

-- Gray sky: Offset = 1 hides the normal sky, low Density = no fog
local atmo = Instance.new("Atmosphere")
atmo.Color = GRAY
atmo.Decay = GRAY
atmo.Density = 0.05
atmo.Offset = 1
atmo.Glare = 0
atmo.Haze = 0
atmo.Parent = Lighting

-- Water: calm it down but keep it visible
local Terrain = Workspace:FindFirstChildOfClass("Terrain")
if Terrain then
	Terrain.WaterWaveSize = 0
	Terrain.WaterWaveSpeed = 0
end

local function optimize(obj)
	if obj:IsA("Terrain") then return end -- leave grass/ground/water alone
	if obj:IsA("BasePart") then
		obj.CastShadow = false
		if FLAT_MATERIALS then
			obj.Reflectance = 0
			obj.Material = Enum.Material.SmoothPlastic
		end
	elseif HIDE_DECALS and (obj:IsA("Decal") or obj:IsA("Texture")) then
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
