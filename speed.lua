local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "SpeedGUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Main box
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(300, 170)
main.Position = UDim2.new(1, -320, 0, 50)
main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

-- Title / drag area
local title = Instance.new("TextButton")
title.Size = UDim2.new(1, -45, 0, 40)
title.BackgroundTransparency = 1
title.Text = "⚡ SPEED"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.Parent = main

-- Close button
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(35, 35)
close.Position = UDim2.new(1, -40, 0, 3)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 16
close.Font = Enum.Font.GothamBold
close.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
close.Parent = main

Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)

-- Speed input
local input = Instance.new("TextBox")
input.Size = UDim2.new(1, -30, 0, 42)
input.Position = UDim2.fromOffset(15, 50)
input.PlaceholderText = "Enter speed (max 1,000,000)"
input.Text = ""
input.TextColor3 = Color3.new(1, 1, 1)
input.TextSize = 15
input.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
input.Parent = main

Instance.new("UICorner", input).CornerRadius = UDim.new(0, 8)

-- Apply button
local apply = Instance.new("TextButton")
apply.Size = UDim2.new(1, -30, 0, 45)
apply.Position = UDim2.fromOffset(15, 105)
apply.Text = "APPLY SPEED"
apply.TextColor3 = Color3.new(1, 1, 1)
apply.TextSize = 17
apply.Font = Enum.Font.GothamBold
apply.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
apply.Parent = main

Instance.new("UICorner", apply).CornerRadius = UDim.new(0, 8)

-- Round restore button
local restore = Instance.new("TextButton")
restore.Size = UDim2.fromOffset(60, 60)
restore.Position = UDim2.new(1, -80, 0, 50)
restore.Text = "⚡"
restore.TextColor3 = Color3.new(1, 1, 1)
restore.TextSize = 25
restore.Font = Enum.Font.GothamBold
restore.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
restore.Visible = false
restore.Parent = gui

Instance.new("UICorner", restore).CornerRadius = UDim.new(1, 0)

-- Dragging function
local function makeDraggable(handle, object)
	local dragging = false
	local dragStart
	local startPosition

	handle.InputBegan:Connect(function(inputObject)
		if inputObject.UserInputType == Enum.UserInputType.MouseButton1
			or inputObject.UserInputType == Enum.UserInputType.Touch then

			dragging = true
			dragStart = inputObject.Position
			startPosition = object.Position

			inputObject.Changed:Connect(function()
				if inputObject.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(inputObject)
		if not dragging then
			return
		end

		if inputObject.UserInputType == Enum.UserInputType.MouseMovement
			or inputObject.UserInputType == Enum.UserInputType.Touch then

			local delta = inputObject.Position - dragStart

			object.Position = UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset + delta.X,
				startPosition.Y.Scale,
				startPosition.Y.Offset + delta.Y
			)
		end
	end)
end

makeDraggable(title, main)
makeDraggable(restore, restore)

-- Apply speed
apply.Activated:Connect(function()
	local value = tonumber(input.Text)

	if value then
		value = math.clamp(math.floor(value), 1, 1000000)
		input.Text = tostring(value)

		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if humanoid then
			humanoid.WalkSpeed = value
		end
	end
end)

-- Close
close.Activated:Connect(function()
	main.Visible = false
	restore.Visible = true
end)

-- Restore
restore.Activated:Connect(function()
	main.Visible = true
	restore.Visible = false
end)

-- Keep speed after respawning
player.CharacterAdded:Connect(function(character)
	local humanoid = character:WaitForChild("Humanoid")

	local value = tonumber(input.Text)

	if value then
		humanoid.WalkSpeed = math.clamp(value, 1, 1000000)
	end
end)