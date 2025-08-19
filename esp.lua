--!strict

-- Get the Players service from the game.
local Players = game:GetService("Players")

-- Define the properties for the highlight effect.
-- You can change these values to customize the look.
local highlightColor = Color3.new(1, 0, 0) -- A bright red color
local highlightTransparency = 0.5 -- How transparent the highlight is
local highlightFillTransparency = 0.8 -- How transparent the fill inside the outline is

-- A function to add a highlight and a nametag to a player's character.
local function addHighlightAndNametagToCharacter(character: Model, player: Player)
	
	-- Add the highlight effect to all parts of the character.
	for _, part in character:GetDescendants() do
		-- Check if the part is a BasePart (like a MeshPart, Part, or UnionOperation).
		if part:IsA("BasePart") then
			-- Create a new Highlight instance.
			local highlight = Instance.new("Highlight")
			
			-- Set the properties of the highlight.
			highlight.OutlineColor = highlightColor
			highlight.OutlineTransparency = highlightTransparency
			highlight.FillTransparency = highlightFillTransparency
			highlight.Enabled = true
			
			-- This property makes the highlight visible through walls.
			highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			
			-- Parent the highlight to the part so it highlights it.
			highlight.Parent = part
		end
	end
	
	-- Find the HumanoidRootPart, which is the center of the character.
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		warn("Could not find HumanoidRootPart for " .. player.Name)
		return
	end

	-- Create a BillboardGui to hold the nametag.
	local nametagGui = Instance.new("BillboardGui")
	nametagGui.Size = UDim2.new(2, 0, 1, 0) -- Set the size of the nametag.
	nametagGui.StudsOffset = Vector3.new(0, 2, 0) -- Position it above the player's head.
	nametagGui.AlwaysOnTop = true -- Make the nametag visible through walls.
	nametagGui.Adornee = humanoidRootPart -- Link the BillboardGui to the character's root part.
	nametagGui.Parent = character
	
	-- Create the TextLabel inside the BillboardGui.
	local nametagLabel = Instance.new("TextLabel")
	nametagLabel.Text = player.Name -- Set the text to the player's name.
	nametagLabel.Font = Enum.Font.SourceSans -- Choose a font.
	nametagLabel.TextSize = 14
	nametagLabel.TextColor3 = Color3.new(1, 1, 1) -- White text.
	nametagLabel.BackgroundTransparency = 1 -- Make the background completely transparent.
	nametagLabel.TextStrokeTransparency = 0 -- Add a black outline to the text for visibility.
	nametagLabel.Size = UDim2.new(1, 0, 1, 0)
	nametagLabel.Parent = nametagGui
end

-- A function to remove highlights and nametags from a player's character.
local function removeHighlightAndNametagFromCharacter(character: Model)
	-- Iterate through all descendants of the character to find the highlights and nametags.
	for _, child in character:GetDescendants() do
		-- If a child is a Highlight or a BillboardGui instance, destroy it.
		if child:IsA("Highlight") or child:IsA("BillboardGui") then
			child:Destroy()
		end
	end
end

-- Connect a function to the PlayerAdded event.
-- This will automatically highlight any new players who join the game.
Players.PlayerAdded:Connect(function(player: Player)
	-- Wait for the player's character to be added.
	player.CharacterAdded:Connect(function(character: Model)
		addHighlightAndNametagToCharacter(character, player)
	end)
end)

-- Connect a function to the PlayerRemoving event.
-- This cleans up the highlights when a player leaves to avoid memory leaks.
Players.PlayerRemoving:Connect(function(player: Player)
	-- Get the player's character if it exists and remove the highlight.
	if player.Character then
		removeHighlightAndNametagFromCharacter(player.Character)
	end
end)

-- Loop through all the players currently in the game and add the highlight to their characters.
for _, player in Players:GetPlayers() do
	-- Check if the player's character already exists.
	if player.Character then
		addHighlightAndNametagToCharacter(player.Character, player)
	end
end
