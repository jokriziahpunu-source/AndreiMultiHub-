--==============================================================
--   FISH FOR SECRET ANIMALS  ·  PAUL HUB
--   discord.gg/c3WbTW4Hc
--==============================================================

local unpack_ = unpack or table.unpack

if game:GetService("CoreGui"):FindFirstChild("ToraScript") then
	game:GetService("CoreGui").ToraScript:Destroy()
end

local lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/liebertsx/Tora-Library/main/src/librarynew", true))()
local v3 = lib:CreateWindow("Paul Hub")

task.spawn(function()
	local now = tick()
	local t1 = { "%H", "%M", "%S" }

	while task.wait() do
		if tick() - now >= 1 then
			now = tick()
			os.date(table.concat(t1, ":"))
		end
	end
end)
v3.AddToggle(v3, {
	text = "Instant Cast",
	flag = "toggle",
	state = false,
	callback = function(p1)
		_G.Cast = p1
		print("Cast: ", p1)

		if not p1 then
			return
		end

		Cast()
	end
})

function Cast()
	if _G.CastRunning then
		return
	end

	_G.Cast = true
	_G.CastRunning = true
	task.spawn(function()
		local Players = game:GetService("Players")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local LocalPlayer = Players.LocalPlayer
		local Remotes = ReplicatedStorage:WaitForChild("Remotes")
		local CastBegin = Remotes:WaitForChild("CastBegin")
		local Cast_ = Remotes:WaitForChild("Cast")
		local ClaimCatch = Remotes:WaitForChild("ClaimCatch")
		local CastEnd = Remotes:WaitForChild("CastEnd")

		while _G.Cast do
			local _ = pcall(function()
				local Character = LocalPlayer.Character

				if Character then
					Character = Character:FindFirstChild("HumanoidRootPart")
				end

				if not Character then
					return
				end

				Character.CFrame = workspace.Map.Spawn.LaunchLedge.CastGlow.CFrame

				local function v17()
					return CastBegin:InvokeServer()
				end

				task.wait(0.2)

				local ok, result = pcall(v17)

				if not ok or result ~= true then
					task.wait(1.5)

					return
				end

				task.wait(0.2)

				local function v22()
					return Cast_:InvokeServer(1, 1)
				end

				local ok2, result2 = pcall(v22)

				if not ok2 or (type(result2) ~= "table" or not result2.Id) then
					local function v25()
						CastEnd:FireServer()
					end

					pcall(v25)
					task.wait(1.5)

					return
				end

				local function v26()
					return ClaimCatch:InvokeServer(result2.Id)
				end

				local ok3, result3 = pcall(v26)

				if ok3 and result3 then
					task.wait(0.5)

					return
				end

				pcall(function()
					CastEnd:FireServer()
				end)
				task.wait(0.5)
			end)
		end

		_G.CastRunning = false
	end)
end

v3.AddToggle(v3, {
	text = "Equip Best",
	flag = "toggle",
	state = false,
	callback = function(p2)
		_G.Equip = p2
		print("Equip: ", p2)

		if not p2 then
			return
		end

		Equip()
	end
})

function Equip()
	spawn(function()
		_G.Equip = true

		while _G.Equip do
			wait()
			pcall(function()
				game:GetService("ReplicatedStorage").Remotes.FillPen:FireServer()
				wait(1)
			end)
		end
	end)
end

v3.AddToggle(v3, {
	text = "Upgrade All",
	flag = "toggle",
	state = false,
	callback = function(p3)
		_G.Upgrade = p3
		print("Upgrade: ", p3)

		if not p3 then
			return
		end

		Upgrade()
	end
})

function Upgrade()
	spawn(function()
		_G.Upgrade = true

		while _G.Upgrade do
			wait()

			local function v29()
				game:GetService("ReplicatedStorage").Remotes.BuyTier:InvokeServer(unpack_({ unpack({ "Bar" }) }))
				game:GetService("ReplicatedStorage").Remotes.BuyTier:InvokeServer(unpack({ "Pen" }))

				local Players = game:GetService("Players")
				local ReplicatedStorage = game:GetService("ReplicatedStorage")
				local LocalPlayer = Players.LocalPlayer
				local Remotes = ReplicatedStorage.Remotes

				for k, v in pairs({
					Rod = {
						"Wooden",
						"SteelGold",
						"Gold",
						"Crystal",
						"Ruby",
						"Emerald",
						"Frozen",
						"Toxic",
						"Obsidian",
						"Disco",
						"Angel",
						"Magma",
						"Diamond",
						"Storm",
						"Kraken",
						"Galaxy",
						"Solar",
						"Void",
						"Prismatic",
						"Celestial",
						"Amber",
						"Unicorn",
						"Thunder",
						"Shadow",
						"Abyssal",
						"Leviathan",
						"Dragon",
						"Cosmic",
						"Infinity",
						"Omnipotent",
						"Rocket",
						"UFO",
						"Rift",
						"VoidEye"
					},
					Bait = {
						"Worm",
						"Cricket",
						"Shrimp",
						"Squid",
						"GoldenLure",
						"RainbowLure",
						"LuckyCharm",
						"RainbowWorm",
						"PrismBait",
						"MythicMagnet",
						"SecretSiren",
						"JackpotBait",
						"DoubleHook",
						"NeptunePearl",
						"DivineBait"
					}
				}) do
					local attribute = LocalPlayer:GetAttribute(k)

					for i, v2 in ipairs(v) do
						if v2 == attribute then
							local v39 = v[i + 1]

							if v39 then
								Remotes.Buy:InvokeServer(k, v39)

								if k == "Bait" then
									Remotes.Equip:InvokeServer(k, v39)
								end
							end

							break
						end
					end
				end

				wait(1)
			end

			pcall(v29)
		end
	end)
end

v3.AddToggle(v3, {
	text = "x2 Train",
	flag = "toggle",
	state = false,
	callback = function(p4)
		_G.Train = p4
		print("Train: ", p4)

		if not p4 then
			return
		end

		Train()
	end
})

function Train()
	spawn(function()
		_G.Train = true

		while _G.Train do
			wait()
			pcall(function()
				game:GetService("ReplicatedStorage").Remotes.DoubleRep:FireServer()
				wait(1)
			end)
		end
	end)
end

v3.AddButton(v3, {
	text = "Sell All",
	flag = "button",
	callback = function()
		local pairs_ = pairs
		local FishList = game:GetService("Players").LocalPlayer.PlayerGui.SellListGui.Sell.Panel.FishList

		for _, descendant in pairs_(FishList.GetDescendants(FishList)) do
			local match = descendant.Name:match("^Sell_(%d+)$")
			local v45

			if match then
				v45 = descendant.Where.Visible == false
			else
				v45 = match
			end

			if v45 then
				local t2 = { tostring(match) }

				game:GetService("ReplicatedStorage").Remotes.SellBeast:InvokeServer(unpack(t2))
			end
		end
	end
})
v3:AddLabel({
	text = "Discord: discord.gg/c3WbTW4Hc"
})
pcall(function()
	v3:AddButton({
		text = "Copy Discord Link",
		flag = "button",
		callback = function()
			if setclipboard then
				setclipboard("https://discord.gg/c3WbTW4Hc")
			end
		end
	})
end)
lib:Init()