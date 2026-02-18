--// SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

local LP = Players.LocalPlayer

--// STATES
local AimEnabled = true
local LockEnabled = false
local LockedTarget = nil

local Prediction = 0.15
local CamSmooth = 0.25

local NameESPEnabled = false
local ESPObjects = {}

--------------------------------------------------
-- MOBILE UI
--------------------------------------------------

local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "MobileAimUI"

local main = Instance.new("Frame", gui)
main.Size = UDim2.fromScale(0.45, 0.4)
main.Position = UDim2.fromScale(0.5, 0.55)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(15,15,15)
Instance.new("UICorner", main)

local layout = Instance.new("UIListLayout", main)
layout.Padding = UDim.new(0, 8)

local function createButton(text, callback)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -10, 0, 50)
	b.BackgroundColor3 = Color3.fromRGB(30,30,30)
	b.TextColor3 = Color3.new(1,1,1)
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.Parent = main
	Instance.new("UICorner", b)

	b.MouseButton1Click:Connect(function()
		callback(b)
	end)

	return b
end

--------------------------------------------------
-- BUTTONS
--------------------------------------------------

local lockBtn = createButton("Lock: OFF", function(btn)
	LockEnabled = not LockEnabled
	LockedTarget = nil

	btn.Text = LockEnabled and "Lock: ON" or "Lock: OFF"
	btn.BackgroundColor3 = LockEnabled
		and Color3.fromRGB(0,170,0)
		or Color3.fromRGB(30,30,30)
end)

local espBtn = createButton("Name ESP: OFF", function(btn)
	NameESPEnabled = not NameESPEnabled

	btn.Text = NameESPEnabled and "Name ESP: ON" or "Name ESP: OFF"
	btn.BackgroundColor3 = NameESPEnabled
		and Color3.fromRGB(0,170,0)
		or Color3.fromRGB(30,30,30)
end)

--------------------------------------------------
-- TARGET FIND (SCREEN CENTER FOR MOBILE)
--------------------------------------------------

local function getClosest()
	local viewport = Camera.ViewportSize
	local center = Vector2.new(viewport.X/2, viewport.Y/2)

	local closest, dist

	for _,p in pairs(Players:GetPlayers()) do
		if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			local pos, vis = Camera:WorldToViewportPoint(
				p.Character.HumanoidRootPart.Position
			)

			if vis then
				local d = (Vector2.new(pos.X,pos.Y) - center).Magnitude

				if not dist or d < dist then
					dist = d
					closest = p
				end
			end
		end
	end

	return closest
end

--------------------------------------------------
-- AIM LOOP
--------------------------------------------------

RunService.RenderStepped:Connect(function()
	if not AimEnabled or not LockEnabled then return end

	if not LockedTarget then
		LockedTarget = getClosest()
	end

	if LockedTarget and LockedTarget.Character then
		local hrp = LockedTarget.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return end

		local targetPos = hrp.Position + (hrp.Velocity * Prediction)

		Camera.CFrame = Camera.CFrame:Lerp(
			CFrame.new(Camera.CFrame.Position, targetPos),
			CamSmooth
		)
	end
end)

--------------------------------------------------
-- NAME ESP SYSTEM
--------------------------------------------------

local function createNameESP(player)
	if player == LP or ESPObjects[player] then return end

	local function setup(char)
		local head = char:WaitForChild("Head",5)
		if not head then return end

		local billboard = Instance.new("BillboardGui")
		billboard.Size = UDim2.new(0,200,0,40)
		billboard.StudsOffset = Vector3.new(0,2.5,0)
		billboard.AlwaysOnTop = true
		billboard.Parent = head

		local text = Instance.new("TextLabel", billboard)
		text.Size = UDim2.new(1,0,1,0)
		text.BackgroundTransparency = 1
		text.Text = player.DisplayName
		text.TextColor3 = Color3.new(1,1,1)
		text.TextStrokeTransparency = 0
		text.Font = Enum.Font.GothamBold
		text.TextSize = 12

		ESPObjects[player] = billboard
	end

	if player.Character then
		setup(player.Character)
	end

	player.CharacterAdded:Connect(setup)
end

local function removeNameESP(player)
	if ESPObjects[player] then
		ESPObjects[player]:Destroy()
		ESPObjects[player] = nil
	end
end

RunService.RenderStepped:Connect(function()
	if NameESPEnabled then
		for _,p in pairs(Players:GetPlayers()) do
			createNameESP(p)
		end
	else
		for p,_ in pairs(ESPObjects) do
			removeNameESP(p)
		end
	end
end)

Players.PlayerRemoving:Connect(removeNameESP)
