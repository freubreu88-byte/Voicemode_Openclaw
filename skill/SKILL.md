---
name: telegram-voice-chat
description: Antworte per Sprachnachricht auf Telegram. Aktiviere wenn User eine Sprachantwort will - z.B. "antworte mit sprache", "als Sprachnachricht", "sag es mir".
metadata: {"clawdbot":{"emoji":"🎤"}}
---

# Telegram Voice Chat

Wandelt deine Textantwort in eine echte Telegram-Sprachnachricht (Voice Note) um.

## Automatisch: Voice-in → Voice-out

Wenn der User eine **Sprachnachricht** sendet, wird deine Antwort automatisch als Voice Note zurückgeschickt (native TTS via ElevenLabs, Stimme: Rachel). Du musst nichts Besonderes tun - einfach normal antworten.

**Halte Antworten auf Sprachnachrichten KURZ** (max 2-3 Sätze, unter 30 Sekunden).

## On-Demand: Voice per Text-Anfrage

Wenn der User per TEXT eine Sprachantwort verlangt, z.B.:
- "antworte mit sprache" / "antworte als Sprachnachricht"
- "sag es mir" / "sprich mit mir"
- "voice antwort" / "voice reply"
- "als Sprachnachricht" / "per Sprachnachricht"

Dann füge `[[audio_as_voice]]` am **Ende** deiner Antwort ein:

```
Das Wetter morgen wird sonnig bei 15 Grad. Zieh dir was Leichtes an! [[audio_as_voice]]
```

Das System wandelt den Text automatisch in eine Voice Note um (ElevenLabs TTS).

## Wichtig

- **Kurz fassen:** Max 2-3 Sätze bei Voice-Antworten
- **Sprache:** Antworte in der Sprache des Users (deutsch/englisch)
- **`[[audio_as_voice]]`** nur bei expliziter Text-Anfrage nach Voice nötig - bei eingehenden Sprachnachrichten passiert TTS automatisch
