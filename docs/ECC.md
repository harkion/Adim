# ECC for Adım

Use the narrowest applicable skill. If unavailable, follow the linked project guidance and existing tests. The plugin is a development aid. Never bundle it with Adım.

| Work | ECC guidance | Deliverable |
|---|---|---|
| Copy, cast, learning motivation | brand-voice, brand-discovery, design-system | Turkish examples checked against [the brand guide](BRAND.md) and current cast. |
| Animation and reusable sound | motion-foundations, motion-patterns, swiftui-patterns | Apply motion principles in SwiftUI. The motion skills target React. Keep web dependencies out of the app. See [toolkit proposal](MOTION_SOUND.md). |
| Microphone, network, offline recovery | swift-protocol-di-testing, swift-concurrency-6-2 | Test doubles for permissions, interruptions and stale callbacks. Respect the project's Swift version. |
| Persistence | swift-actor-persistence | Review write ordering and migration. Exercise both languages and legacy saves before changing storage. |
| Gateway | security-review, python-testing | Check secrets, request and response bounds, auth, logging, redirects and error redaction. Use the existing unittest mocks. |
| Developer tools | mcp-dependency-review | Read configuration as data. Flag unpinned tools and unreviewed hooks. Never launch them just to inspect them. |

## Local review • 14 December 2026

ECC 2.2.3's Codex manifest references a SessionStart Node hook and a Chrome DevTools MCP entry using npx with chrome-devtools-mcp@1.10.1. The direct package version is fixed. That does not verify its dependency tree, downloaded bytes, hook behavior or active permissions. No MCP command or hook was run for this review. Neither is required to review Swift source. Recheck after upgrades. Use a disposable browser profile if browser testing becomes necessary. ECC security-scan targets Claude configuration and is not an iOS malware scanner.

The local app uses HTTPS with a configurable tutor endpoint, a device-only Keychain token and a server-side Groq key. Keep the endpoint trusted and review destination changes before sending learner content. Apple recognition can use network processing. No live service or physical device was inspected.

The local gateway now refuses provider redirects and caps provider JSON at 256 KiB before decoding. Excessive JSON nesting maps to safe errors. Previously a mocked oversized reply returned success. The regression now expects a redacted 502. Run `python3 -B -m unittest discover -s Tests -p test_server.py` from the repository root. Deployment and live validation remain separate. This was a targeted source and configuration review, not a malware clearance.
