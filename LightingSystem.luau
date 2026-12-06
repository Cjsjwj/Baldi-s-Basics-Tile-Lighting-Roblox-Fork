--!optimize 2
--!native
local CollectionService = game:GetService("CollectionService")
local Runservice = game:GetService("RunService")
local Emitters = {}
local Receivers = {}
local Baked = script:GetAttribute("Baked") --Enables Baked lighting.

for _, tagged in CollectionService:GetTagged("LightEmitter") do
	table.insert(Emitters, tagged)
end
for _, tagged in CollectionService:GetTagged("LightReceiver") do
	table.insert(Receivers, tagged)
end
CollectionService:GetInstanceAddedSignal("LightEmitter"):Connect(function(instance)
	table.insert(Emitters, instance)
end)
CollectionService:GetInstanceRemovedSignal("LightEmitter"):Connect(function(instance)
	table.remove(Emitters, instance)
end)
CollectionService:GetInstanceAddedSignal("LightReceiver"):Connect(function(instance)
	table.insert(Receivers, instance)
end)
CollectionService:GetInstanceRemovedSignal("LightReceiver"):Connect(function(instance)
	table.remove(Receivers, instance)
end)

local function CheckTextures(receiver:Part, finalColor : Color3)
	for _, Texture in receiver:GetDescendants() do
		if Texture:IsA("Texture") then
			Texture.Color3 = finalColor
		elseif Texture:IsA("Decal") then
			Texture.Color3 = finalColor
		elseif Texture:IsA("ImageLabel") then
			Texture.ImageColor3 = finalColor
		elseif Texture:IsA("Beam") then
			Texture.Color = ColorSequence.new(finalColor)
		end
	end
end

local function UpdateLights()
	for _,receiver:BasePart in pairs(Receivers) do
		local finalColor = Color3.new(0,0,0)
		for _,emitter:BasePart in pairs(Emitters) do
			local emitterColor = emitter:GetAttribute("Color") :: Color3
			local emitterIntensity = emitter:GetAttribute("Intensity") :: number
			local emitterRange = emitter:GetAttribute("Range") :: number
			
			local distance = (receiver.Position - emitter.Position).Magnitude
			local distancePercentage = (emitterRange-distance) / emitterRange
			if (distance > emitterRange)  then 
				continue
			end
			local r = math.clamp((finalColor.R + emitterColor.R) * distancePercentage, 0,1) * emitterIntensity
			local g = math.clamp((finalColor.G + emitterColor.G) * distancePercentage, 0,1) * emitterIntensity
			local b = math.clamp((finalColor.B + emitterColor.B) * distancePercentage, 0,1) * emitterIntensity
			finalColor = Color3.new(r,g,b)
		end
		receiver.Color = finalColor
		CheckTextures(receiver, receiver.Color)
	end
end

UpdateLights()
if not Baked then
	Runservice.PreRender:Connect(function()
		UpdateLights()
	end)
end