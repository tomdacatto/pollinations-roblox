# Pollinations NPC for Roblox

Give an NPC a persona and a real conversation, powered by [Pollinations](https://gen.pollinations.ai) text models — a few lines of Luau, no backend server.

Built for [pollinations/pollinations#15583](https://github.com/pollinations/pollinations/issues/15583).

## Install

1. In Roblox Studio, add a **ModuleScript** directly under **ServerScriptService**, name it `PollinationsNPC`, and paste in [`src/PollinationsNPC.lua`](src/PollinationsNPC.lua).
2. Add a **Script** directly under **ServerScriptService** (a sibling of `PollinationsNPC`, not nested) and paste in [`src/server/TalkingNPC.server.lua`](src/server/TalkingNPC.server.lua) — or write your own using the API below.
3. Add a **LocalScript** under **StarterPlayer → StarterPlayerScripts** and paste in [`src/client/NPCChatBubble.client.lua`](src/client/NPCChatBubble.client.lua), so replies show as chat bubbles.
4. In **Home → Game Settings → Security**, enable **Allow HTTP Requests**.
5. Add your API key to the game's [secrets store](https://create.roblox.com/docs/cloud-services/secrets) (Creator Dashboard → your game → Secrets) named `POLLINATIONS_API_KEY`. Get a free key at [enter.pollinations.ai/keys](https://enter.pollinations.ai/keys) — no credit card needed. For local testing in Studio, add the same secret under **File → Experience Settings → Security → Local Secrets** (live-server secrets aren't available during local playtesting).
6. Place a Part named `NPCPart` in the workspace (the example script's stand-in for an NPC rig) and press Play.

## Usage

```lua
local PollinationsNPC = require(game.ServerScriptService.PollinationsNPC)

local npc = PollinationsNPC.new({
    persona = "You are a friendly shopkeeper.",
    model = "openai", -- any model from gen.pollinations.ai/text/models
})

local reply = npc:Say("Hi there!")
print(reply)
```

## API

### `PollinationsNPC.new(config)`

| Field | Type | Default | Description |
|---|---|---|---|
| `persona` | string | `"You are a friendly NPC in a video game."` | System prompt defining the NPC's personality |
| `model` | string | `"openai"` | Any model from [gen.pollinations.ai/text/models](https://gen.pollinations.ai/text/models) |
| `secretName` | string | `"POLLINATIONS_API_KEY"` | Name of the secret holding your API key |
| `maxHistory` | number | `10` | Messages kept in conversation before trimming |
| `fallbackReply` | string | `"Hmm, I didn't catch that. Try again?"` | Returned if the request fails, the secret is missing, or the response is malformed |

### `npc:Say(playerMessage)`

Sends the message plus conversation history to Pollinations and returns the NPC's reply as a string. Runs on the calling thread (`HttpService:RequestAsync` yields) — call it from a `Script`, never from a `LocalScript` (secrets and `HttpService` requests with secrets are server-only).

## How replies reach the player

`Say` returns plain text; showing it is up to you. The bundled example fires a `RemoteEvent` (`NPCReply`, auto-created under `ReplicatedStorage`) to all clients with the NPC's part and the reply text, and a `LocalScript` calls [`TextChatService:DisplayBubble`](https://create.roblox.com/docs/reference/engine/classes/TextChatService#DisplayBubble) to show it as a chat bubble above the NPC — the modern, non-player-character-capable bubble API, not the legacy `Chat:Chat()` call.

## What goes over the wire

`Say` makes one HTTPS request from the server ([`src/PollinationsNPC.lua`](src/PollinationsNPC.lua)):

```lua
HttpService:RequestAsync({
    Url = "https://gen.pollinations.ai/v1/chat/completions",
    Method = "POST",
    Headers = {
        ["Content-Type"] = "application/json",
        ["Authorization"] = secret:AddPrefix("Bearer "), -- HttpService:GetSecret(...), the Roblox secrets store
    },
    Body = HttpService:JSONEncode({ model = "openai", messages = history }),
})
```

The reply text is `choices[1].message.content` of the JSON response.

## Status

Built and reviewed against the official Roblox docs for [Secrets](https://create.roblox.com/docs/cloud-services/secrets), [HttpService](https://create.roblox.com/docs/reference/engine/classes/HttpService), and [TextChatService](https://create.roblox.com/docs/reference/engine/classes/TextChatService); not yet run inside Roblox Studio (no Studio install in the build environment). **The App URL for this submission is this repository, not a published place** — publishing a live playable example needs a Roblox account and Studio, which this environment doesn't have; a maintainer (or the next contributor) can drop these three scripts into a baseplate and publish it in a couple of minutes. [Issues](https://github.com/tomdacatto/pollinations-roblox/issues) and PRs welcome.

## Credit

Uses the [Pollinations API](https://pollinations.ai). Referenced [pollinations/pollinations#14817](https://github.com/pollinations/pollinations/pull/14817) (an earlier, unmerged draft of a Roblox NPC SDK) while designing the `Say` API shape.

## License

MIT
