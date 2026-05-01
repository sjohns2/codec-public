# Codec

Codec is a private messaging iOS app built in Swift. It uses audio as its primary communication medium — users record voice messages that are transcribed and delivered in real time. Channels ("frequencies") can be AI-powered, routing messages through OpenClaw for intelligent responses.

## What it does

- **Audio messaging** — record, send, and play back voice messages with live transcription
- **Real-time delivery** — messages sync instantly across devices via Convex subscriptions
- **AI frequencies** — dedicated channels where messages are relayed to an AI and responses are delivered back into the conversation
- **Authentication** — secure user auth with session management
- **Native iOS** — built entirely in Swift with a clean, minimal interface

## Tech stack

- **iOS:** Swift + SwiftUI
- **Real-time backend:** Convex (TypeScript)
- **AI integration:** OpenClaw
- **Reactive data:** Combine framework

## Featured file: `MessageManager.swift`

`MessageManager.swift` is the core data layer for the messaging feature. It manages real-time Convex subscriptions using Combine publishers, handles async send mutations, fetches audio file URLs from Convex storage, and routes messages to the OpenClaw AI relay — all in one clean, observable class.

---

*This is a curated public excerpt of a private project. See the full timeline at [waystation19.com](https://waystation19.com).*
