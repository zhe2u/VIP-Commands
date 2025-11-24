local gamepassId = 123456 // gamepass id

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local function enableVIPCommands(player)
	player.Chatted:Connect(function(msg)
		msg = string.lower(msg)
		local args = string.split(msg, " ")

		local character = player.Character or player.CharacterAdded:Wait()
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return end

		if args[1] == "/size" then
			if args[2] then
				local scale = tonumber(args[2])
				if scale and scale > 0 and scale <= 3 then
					local scales = {"BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale"}
					for _, name in ipairs(scales) do
						local s = humanoid:FindFirstChild(name)
						if s then
							s.Value = scale
						end
					end
				end
			end
		end

		if args[1] == "/speed" then
			humanoid.WalkSpeed += 5
		end

		if args[1] == "/trail" and args[2] then
			local colorName = string.lower(args[2])
			local colorMap = {
				pink = Color3.fromRGB(255, 105, 180),
				biru = Color3.fromRGB(0, 170, 255),
				ungu = Color3.fromRGB(170, 0, 255),
				merah = Color3.fromRGB(255, 0, 0),
				hijau = Color3.fromRGB(0, 255, 0),
				kuning = Color3.fromRGB(255, 255, 0),
				hitam = Color3.fromRGB(0, 0, 0),
				putih = Color3.fromRGB(255, 255, 255),
				cyan = Color3.fromRGB(0, 255, 255),
				emas = Color3.fromRGB(255, 215, 0),
				oranye = Color3.fromRGB(255, 140, 0),
				abu = Color3.fromRGB(180, 180, 180),
				pelangi = nil 
			}

			local color = colorMap[colorName]
			for _, v in pairs(character:GetChildren()) do
				if v:IsA("Trail") or v:IsA("ParticleEmitter") then
					v:Destroy()
				end
			end

			local parts = {
				character:FindFirstChild("Left Leg") or character:FindFirstChild("LeftLowerLeg"),
				character:FindFirstChild("Right Leg") or character:FindFirstChild("RightLowerLeg"),
				character:FindFirstChild("Left Arm") or character:FindFirstChild("LeftLowerArm"),
				character:FindFirstChild("Right Arm") or character:FindFirstChild("RightLowerArm")
			}

			local rainbowSequence = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255,0,0)),
				ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255,128,0)),
				ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255,255,0)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0,255,0)),
				ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0,0,255)),
				ColorSequenceKeypoint.new(0.83, Color3.fromRGB(75,0,130)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(148,0,211))
			})

			for _, part in pairs(parts) do
				if part then
					local att1 = Instance.new("Attachment", part)
					local att2 = Instance.new("Attachment", part)
					att2.Position = Vector3.new(0, -1, 0)

					local trail = Instance.new("Trail")
					trail.Attachment0 = att1
					trail.Attachment1 = att2
					trail.Lifetime = 0.8
					trail.LightEmission = 1
					trail.MinLength = 0.05
					trail.Transparency = NumberSequence.new(0, 1)
					trail.Enabled = true

					if colorName == "pelangi" then
						trail.Color = rainbowSequence
					else
						trail.Color = ColorSequence.new(color)
					end
					trail.Parent = part
				end
			end

			local aura = Instance.new("ParticleEmitter")
			aura.Texture = "rbxassetid://296874871"
			aura.LightEmission = 1
			aura.Lifetime = NumberRange.new(0.8, 1.5)
			aura.Rate = 40
			aura.Speed = NumberRange.new(1, 4)
			aura.SpreadAngle = Vector2.new(360, 360)
			aura.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1.8),
				NumberSequenceKeypoint.new(1, 0)
			})
			aura.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.2),
				NumberSequenceKeypoint.new(1, 1)
			})
			aura.Parent = character:FindFirstChild("HumanoidRootPart")

			if colorName == "pelangi" then
				aura.Color = rainbowSequence
			else
				aura.Color = ColorSequence.new(color)
			end
		end

		if args[1] == "/reset" then
			humanoid.WalkSpeed = 16
			humanoid.JumpPower = 50
			for _, name in ipairs({"BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale"}) do
				local s = humanoid:FindFirstChild(name)
				if s then s.Value = 1 end
			end
		end
	end)
end

Players.PlayerAdded:Connect(function(player)
	local success, hasPass = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, gamepassId)
	end)

	if success and hasPass then
		enableVIPCommands(player)
	end
end)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, purchasedPassID, wasPurchased)
	if wasPurchased and purchasedPassID == gamepassId then
		enableVIPCommands(player)
	end
end)
