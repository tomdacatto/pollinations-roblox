-- Place this Script directly under ServerScriptService, as a sibling of
-- PollinationsNPC (as a ModuleScript, not nested in a subfolder). The
-- RemoteEvent "NPCReply" is created under ReplicatedStorage automatically
-- below if it's missing.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PollinationsNPC = require(script.Parent:WaitForChild("PollinationsNPC"))

local npcReplyEvent = ReplicatedStorage:FindFirstChild("NPCReply")
if not npcReplyEvent then
	npcReplyEvent = Instance.new("RemoteEvent")
	npcReplyEvent.Name = "NPCReply"
	npcReplyEvent.Parent = ReplicatedStorage
end

local npc = PollinationsNPC.new({
	persona = "You are Grix, a grumpy but helpful blacksmith NPC in a fantasy village. Keep replies to one or two sentences.",
})

local npcPart = workspace:WaitForChild("NPCPart") -- any Part/Model acting as your NPC

local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Talk"
prompt.ObjectText = "Grix the Blacksmith"
prompt.HoldDuration = 0
prompt.MaxActivationDistance = 10
prompt.Parent = npcPart

prompt.Triggered:Connect(function(player)
	local reply = npc:Say(string.format("%s walks up and says hello.", player.Name))
	npcReplyEvent:FireAllClients(npcPart, reply)
end)
