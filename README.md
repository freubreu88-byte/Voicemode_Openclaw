# Voice Mode for OpenClaw (Telegram)

Turn your [OpenClaw](https://openclaw.com) Telegram bot into a voice assistant. Send a voice message, get a voice note back -- powered by ElevenLabs TTS.

## How It Works

```
User sends voice message
  -> OpenClaw transcribes (via gemini-transcribe or similar)
  -> Agent generates text response
  -> ElevenLabs converts text to speech
  -> Telegram sends response as Voice Note (play button, not file)
```

Two modes:

| Mode | Trigger | How |
|------|---------|-----|
| **Automatic** | User sends voice message | Native TTS via `messages.tts` config (`auto: "inbound"`) |
| **On-Demand** | User types "antworte mit sprache" | Agent adds `[[audio_as_voice]]` tag to response |

## Setup

### 1. Configure Native TTS (Recommended)

Add to your `~/.openclaw/openclaw.json` inside the `"messages"` section:

```json
"tts": {
  "auto": "inbound",
  "provider": "elevenlabs",
  "elevenlabs": {
    "apiKey": "YOUR_ELEVENLABS_API_KEY",
    "voiceId": "21m00Tcm4TlvDq8ikWAM",
    "modelId": "eleven_turbo_v2_5",
    "voiceSettings": {
      "stability": 0.5,
      "similarityBoost": 0.75
    }
  }
}
```

See [`openclaw-config-example.jsonc`](openclaw-config-example.jsonc) for the full snippet with comments.

Config is **hot-reloaded** -- no gateway restart needed.

### 2. Install the Skill

```bash
# Copy skill to OpenClaw
cp -r skill/ ~/.openclaw/skills/telegram-voice-chat/

# Make fallback script executable
chmod +x ~/.openclaw/skills/telegram-voice-chat/scripts/tts-respond.sh
```

The SKILL.md teaches the agent when and how to use voice responses.

### 3. (Optional) Fallback Script Credentials

Only needed if you want to use the standalone `tts-respond.sh` script as a fallback:

```bash
cp credentials-example.env ~/.openclaw/credentials/elevenlabs.env
# Edit and add your real API key
```

## Auto Modes

| Mode | Behavior |
|------|----------|
| `"off"` | No automatic TTS |
| `"always"` | Every response becomes a voice note |
| `"inbound"` | Respond with voice when user sends voice message |
| `"tagged"` | Only when agent includes `[[audio_as_voice]]` in its response |

## Voice Selection

Default voice: **Rachel** (`21m00Tcm4TlvDq8ikWAM`) -- warm, professional female.

Popular alternatives (premade, available on all ElevenLabs tiers):

| Voice | ID | Character |
|-------|----|-----------|
| Sarah | `EXAVITQu4vr4xnSDxMaL` | Soft, warm |
| Laura | `FGY2WhTYpPnrIDTdsKH5` | Deeper, sultry |
| Charlotte | `XB0fDUnXU5powFXDhCwa` | Mature, warm |
| Lily | `pFZP5JQG7iQjIQuC4Bku` | British, elegant |
| Brian | `nPczCjzI2devNBz1zQrb` | Deep male, narrative |
| Liam | `TX3LPaxmHKxFdv7VOQHJ` | American, articulate |
| Charlie | `IKne3meq5aSn9XLyUdCD` | Australian, natural |
| George | `JBFqnCBsd6RMkjVDRZzb` | British, charismatic |

Change the voice by updating `voiceId` in your `openclaw.json`.

## The `[[audio_as_voice]]` Directive

OpenClaw has a built-in directive tag that tells the delivery pipeline to send audio as a **Telegram Voice Note** (via `sendVoice`) instead of a file attachment (via `sendAudio`).

When the agent includes `[[audio_as_voice]]` in its response text, the tag is stripped and the audio is delivered as a proper voice bubble with a play button.

Example agent response:
```
Das Wetter morgen wird sonnig bei 15 Grad. [[audio_as_voice]]
```

## Telegram Voice Note Requirements

For Telegram to display audio as a voice note (with play button), the audio must be:
- **OGG container** with **Opus codec**
- **Mono** (single channel)
- Sent via the `sendVoice` API (not `sendAudio`)

The fallback script handles this conversion:
```bash
ffmpeg -i input.mp3 -vn -ac 1 -c:a libopus -b:a 48k -ar 48000 output.ogg
```

Key flags:
- `-ac 1` -- mono (required, stereo shows as file)
- `-c:a libopus` -- Opus codec
- `-vn` -- strip video streams

## Architecture

```
┌─────────────┐    ┌──────────────┐    ┌─────────────┐
│  Telegram    │───>│   OpenClaw    │───>│  ElevenLabs │
│  Voice Msg   │    │   Gateway    │    │  TTS API    │
└─────────────┘    └──────┬───────┘    └──────┬──────┘
                          │                    │
                   transcribe (STT)      text -> audio
                          │                    │
                   ┌──────┴───────┐    ┌──────┴──────┐
                   │   AI Agent   │    │  MP3 -> OGG │
                   │  (response)  │    │  (ffmpeg)   │
                   └──────────────┘    └──────┬──────┘
                                              │
                                       ┌──────┴──────┐
                                       │  sendVoice  │
                                       │  (Telegram)  │
                                       └─────────────┘
```

**Native path** (recommended): OpenClaw handles the entire TTS pipeline internally via `messages.tts` config.

**Fallback path**: The `tts-respond.sh` script handles ElevenLabs API call, ffmpeg conversion, and Telegram sendVoice independently. Useful for debugging or if native TTS has issues.

## File Structure

```
Voicemode_Openclaw/
├── README.md
├── openclaw-config-example.jsonc   # Config snippet for openclaw.json
├── credentials-example.env         # Credentials template (fallback script)
└── skill/
    ├── SKILL.md                    # OpenClaw skill definition
    └── scripts/
        └── tts-respond.sh          # Standalone fallback script
```

## Prerequisites

- [OpenClaw](https://openclaw.com) gateway (v2026.2+)
- [ElevenLabs](https://elevenlabs.io) API key (free tier works, 10k chars/month)
- `ffmpeg` with libopus (for fallback script)
- A Telegram bot connected to OpenClaw

## License

MIT
