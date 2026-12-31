-- FPS Boost: hanya mengubah tampilan di perangkatmu sendiri
local HAPUS_TEXTURE = true  -- ubah ke false kalau note/arrow jadi hilang
local MATIKAN_EFEK  = true  -- partikel, trail, beam, asap, dll

local env = (getgenv and getgenv()) or _G
if env.FPSBoostAktif then return end
env.FPSBoostAktif = true

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local function optimalkan(obj)
	if obj:IsA("Terrain") then
		obj.WaterWaveSize = 0
		obj.WaterWaveSpeed = 0
		obj.WaterReflectance = 0
	elseif obj:IsA("BasePart") then
		obj.CastShadow = false
		obj.Reflectance = 0
		-- Neon dibiarkan supaya note yang menyala tetap terlihat
		if obj.Material ~= Enum.Material.Neon then
			obj.Material = Enum.Material.SmoothPlastic
		end
		if HAPUS_TEXTURE and obj:IsA("MeshPart") then
			obj.TextureID = ""
		end
	elseif HAPUS_TEXTURE and obj:IsA("Decal") then -- termasuk Texture
		obj.Transparency = 1
	elseif HAPUS_TEXTURE and obj:IsA("SpecialMesh") then
		obj.TextureId = ""
	elseif HAPUS_TEXTURE and obj:IsA("SurfaceAppearance") then
		obj:Destroy()
	elseif MATIKAN_EFEK and (obj:IsA("ParticleEmitter") or obj:IsA("Trail")
		or obj:IsA("Beam") or obj:IsA("Smoke") or obj:IsA("Fire")
		or obj:IsA("Sparkles") or obj:IsA("PostEffect") or obj:IsA("Clouds")) then
		obj.Enabled = false
	elseif obj:IsA("Atmosphere") then
		obj.Density = 0
	end
end

local function proses(obj)
	pcall(optimalkan, obj)
end

pcall(function()
	Lighting.GlobalShadows = false
	Lighting.FogEnd = 9e9
end)
pcall(function()
	settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)

-- objek yang muncul belakangan ikut diproses
Workspace.DescendantAdded:Connect(proses)
Lighting.DescendantAdded:Connect(proses)

local jumlah = 0
for _, wadah in ipairs({ Workspace, Lighting }) do
	for _, obj in ipairs(wadah:GetDescendants()) do
		proses(obj)
		jumlah += 1
		if jumlah % 500 == 0 then
			task.wait() -- jeda supaya game tidak freeze
		end
	end
end

print("FPS Boost aktif")
