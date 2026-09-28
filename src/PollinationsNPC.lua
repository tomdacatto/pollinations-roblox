-- Gives an NPC a persona and a running conversation, powered by the
-- Pollinations text API (gen.pollinations.ai). Server-side only: reads the
-- API key from Roblox's secrets store so it's never exposed to clients.
-- https://create.roblox.com/docs/cloud-services/secrets

local HttpService = game:GetService("HttpService")

local API_URL = "https://gen.pollinations.ai/v1/chat/completions"

local PollinationsNPC = {}
PollinationsNPC.__index = PollinationsNPC

function PollinationsNPC.new(config)
	config = config or {}
	local self = setmetatable({}, PollinationsNPC)
	self.model = config.model or "openai"
	self.secretName = config.secretName or "POLLINATIONS_API_KEY"
	self.maxHistory = config.maxHistory or 10
	self.fallbackReply = config.fallbackReply or "Hmm, I didn't catch that. Try again?"
	self.history = { { role = "system", content = config.persona or "You are a friendly NPC in a video game." } }
	return self
end

function PollinationsNPC:Say(playerMessage)
	table.insert(self.history, { role = "user", content = playerMessage })

	local authHeader
	local ok, secret = pcall(HttpService.GetSecret, HttpService, self.secretName)
	if ok then
		authHeader = secret:AddPrefix("Bearer ")
	else
		warn(string.format("[PollinationsNPC] secret %q not found (local play needs a Local Secret; see README)", self.secretName))
		table.remove(self.history) -- don't keep an unanswerable turn in history
		return self.fallbackReply
	end

	local body = HttpService:JSONEncode({
		model = self.model,
		messages = self.history,
	})

	local requestOk, result = pcall(function()
		return HttpService:RequestAsync({
			Url = API_URL,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
				["Authorization"] = authHeader,
			},
			Body = body,
		})
	end)

	if not requestOk or not result.Success then
		warn("[PollinationsNPC] request failed: " .. tostring(not requestOk and result or result.StatusMessage))
		table.remove(self.history)
		return self.fallbackReply
	end

	local decodeOk, decoded = pcall(HttpService.JSONDecode, HttpService, result.Body)
	if not decodeOk or not decoded.choices or not decoded.choices[1] then
		warn("[PollinationsNPC] unexpected response body")
		table.remove(self.history)
		return self.fallbackReply
	end

	local reply = decoded.choices[1].message.content
	table.insert(self.history, { role = "assistant", content = reply })

	-- Trim history, always keeping the system prompt at index 1.
	while #self.history > self.maxHistory + 1 do
		table.remove(self.history, 2)
	end

	return reply
end

return PollinationsNPC
