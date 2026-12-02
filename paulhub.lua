-- Alisin ang lumang GUI para hindi mag-doble (ToraScript ang pangalan na ginagamit mismo ng library)
for _, name in ipairs({"ToraScript", "PaulHub"}) do
	local old = game:GetService("CoreGui"):FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local librarynew = loadstring(game:HttpGet("https://raw.githubusercontent.com/liebertsx/Tora-Library/main/src/librarynew", true))()
local paulHubWindow = librarynew:CreateWindow("Paul Hub")

task.spawn(function()
	local v1 = tick()
	local tbl = {"%H", "%M", "%S"}

	while task.wait() do
		if tick() - v1 >= 1 then
			v1 = tick()
			os.date(table.concat(tbl, ":"))
		end
	end
end)

paulHubWindow:AddToggle({
	text = "Perfect Throw",
	flag = "toggle",
	state = false,
	callback = function(throw)
		_G.Throw = throw
		print("Throw: ", throw)

		if throw then
			task.spawn(function()
				local Remotes = game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
				local LocalPlayer = game.Players.LocalPlayer

				while _G.Throw do
					(LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart").CFrame = workspace.StarterArea.CFrame
					task.wait(0.1)

					pcall(function()
						Remotes.Throw_Start:InvokeServer()
					end)

					local tbl = {1}

					pcall(function()
						Remotes.Throw_Resolve:InvokeServer(unpack(tbl))
					end)

					task.wait(0.1)

					pcall(function()
						Remotes.Throw_Complete:InvokeServer()
					end)

					task.wait(0.5)
				end
			end)
		end
	end,
})

paulHubWindow:AddToggle({
	text = "Equip Best",
	flag = "toggle",
	state = false,
	callback = function(equip)
		_G.Equip = equip
		print("Equip: ", equip)

		if equip then
			Equip()
		end
	end,
})

function Equip()
	spawn(function()
		_G.Equip = true
		while _G.Equip do
			wait()
			pcall(function()
				game:GetService("ReplicatedStorage").Remotes.Plot_EquipBest:InvokeServer()
				wait(2)
			end)
		end
	end)
end

paulHubWindow:AddToggle({
	text = "x2 Train",
	flag = "toggle",
	state = false,
	callback = function(train)
		_G.Train = train
		print("Train: ", train)

		if train then
			Train()
		end
	end,
})

function Train()
	spawn(function()
		_G.Train = true
		while _G.Train do
			wait()
			pcall(function()
				local Players = game:GetService("Players")

				for _, v1 in ipairs(getconnections(Players.LocalPlayer.PlayerGui.TrainingSequence.TapBonusLayer.TapBonus.Activated)) do
					v1:Fire()
				end

				wait(0.2)
			end)
		end
	end)
end

paulHubWindow:AddToggle({
	text = "Auto Upgrade",
	flag = "toggle",
	state = false,
	callback = function(upgrade)
		_G.Upgrade = upgrade
		print("Upgrade: ", upgrade)

		if upgrade then
			Upgrade()
		end
	end,
})

function Upgrade()
	spawn(function()
		_G.Upgrade = true
		while _G.Upgrade do
			wait()
			pcall(function()
				game:GetService("ReplicatedStorage").Remotes.Stand_Upgrade:InvokeServer()
				game:GetService("ReplicatedStorage").Remotes.Plot_UpgradeFence:InvokeServer()
				local Remotes = game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
				local CardsScroll = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("FoodShop"):WaitForChild("Main"):WaitForChild("Panel"):WaitForChild("Body"):WaitForChild("CardsScroll")
				local num = 1

				for _, child in ipairs(CardsScroll:GetChildren()) do
					if child.Name:match("^Food%d+$") then
						local v1 = child:FindFirstChild("ActionButton") and child.ActionButton:FindFirstChild("Label")
						if v1 and v1.Text == "EQUIPPED" then
							local v2 = child.Name:match("%d+")
							num = tonumber(v2)
							break
						end
					end
				end

				local v3 = num + 1
				Remotes.Shop_Buy:InvokeServer(v3)
				task.wait(0.3)
				Remotes.Shop_Equip:InvokeServer(v3)
				wait(5)
			end)
		end
	end)
end

paulHubWindow:AddButton({
	text = "Sell All",
	flag = "button",
	callback = function()
		game:GetService("ReplicatedStorage").Remotes.Plot_EquipBest:InvokeServer()
		game:GetService("ReplicatedStorage").Remotes.Plot_SellAll:InvokeServer()
	end,
})

paulHubWindow:AddLabel({text = "Paul Hub"})
librarynew:Init()