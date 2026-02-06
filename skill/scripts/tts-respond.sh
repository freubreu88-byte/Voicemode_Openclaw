#!/usr/bin/env bash
set -euo pipefail

# --- Config ---
if [[ -z "${ELEVENLABS_API_KEY:-}" && -f ~/.openclaw/credentials/elevenlabs.env ]]; then
  source ~/.openclaw/credentials/elevenlabs.env
fi

ELEVENLABS_VOICE_ID="${ELEVENLABS_VOICE_ID:-21m00Tcm4TlvDq8ikWAM}"  # Rachel
BOT_TOKEN=$(jq -r '.channels.telegram.botToken // empty' ~/.openclaw/openclaw.json 2>/dev/null)

# Chat-ID: Prio 1. Argument $2, 2. ENV Variable
CHAT_ID="${2:-${TELEGRAM_CHAT_ID:-}}"

# --- Validation ---
[[ -z "${ELEVENLABS_API_KEY:-}" ]] && { echo "Error: ELEVENLABS_API_KEY is missing" >&2; exit 1; }
[[ -z "$BOT_TOKEN" ]] && { echo "Error: Telegram bot token not found in openclaw.json" >&2; exit 1; }
[[ -z "$CHAT_ID" ]] && { echo "Error: TELEGRAM_CHAT_ID is missing (set env or pass as \$2)" >&2; exit 1; }
[[ -z "${1:-}" ]] && { echo "Usage: tts-respond.sh \"Text to speak\" [chat_id]" >&2; exit 1; }

TEXT="$1"
TS=$(date +%s%N)
MP3="/tmp/tts_${TS}.mp3"
OGG="/tmp/tts_${TS}.ogg"

cleanup() { rm -f "$MP3" "$OGG"; }
trap cleanup EXIT

# --- Step 1: ElevenLabs TTS ---
HTTP_CODE=$(curl -s -w "%{http_code}" -X POST \
  "https://api.elevenlabs.io/v1/text-to-speech/${ELEVENLABS_VOICE_ID}" \
  -H "xi-api-key: ${ELEVENLABS_API_KEY}" \
  -H "Content-Type: application/json" \
  -d "$(jq -n --arg text "$TEXT" '{
    text: $text,
    model_id: "eleven_turbo_v2_5",
    voice_settings: { stability: 0.5, similarity_boost: 0.75 }
  }')" \
  -o "$MP3")

if [[ "$HTTP_CODE" != "200" ]]; then
  echo "Error: ElevenLabs API returned HTTP $HTTP_CODE" >&2
  # Bei Fehler enthält die MP3-Datei die JSON-Fehlermeldung
  cat "$MP3" >&2 2>/dev/null || true
  exit 1
fi

[[ ! -s "$MP3" ]] && { echo "Error: Empty audio from ElevenLabs" >&2; exit 1; }

# --- Step 2: Convert MP3 → OGG/OPUS ---
# -ac 1 = Mono (Pflicht für Telegram Voice Notes, sonst wird es als Datei angezeigt)
# -vn = kein Video-Stream
ffmpeg -i "$MP3" -vn -ac 1 -c:a libopus -b:a 48k -ar 48000 "$OGG" -y -loglevel error || {
  echo "Error: ffmpeg conversion failed" >&2; exit 1
}

# --- Step 3: Send as Telegram Voice Message ---
TG_RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
  "https://api.telegram.org/bot${BOT_TOKEN}/sendVoice" \
  -F "chat_id=${CHAT_ID}" \
  -F "voice=@${OGG}")

TG_HTTP_CODE=$(echo "$TG_RESPONSE" | tail -n1)
TG_BODY=$(echo "$TG_RESPONSE" | head -n -1)

if [[ "$TG_HTTP_CODE" != "200" ]]; then
  echo "Error: Telegram sendVoice failed (HTTP $TG_HTTP_CODE)" >&2
  echo "$TG_BODY" >&2
  exit 1
fi

echo "Voice message sent successfully"
