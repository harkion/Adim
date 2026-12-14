# A reusable motion and sound toolkit

Proposal • no runtime dependency or purchase approved

## Start with one shared event

Try matching a pair. The second card settles in 160 ms, a check appears and two quiet notes confirm the match. With reduced motion, show the check immediately. With sound off or the microphone active, omit the notes. When both are off, the check and VoiceOver confirmation still work. Never delay the next tap.

Experience.swift already creates correct, complete and change cues from sine waves and envelopes. Keep those as a reference. Start with a local Swift package in a separate reusable workspace when implementation is approved. Keep Adım's characters, translations, progress, speech and colors in the host app.

| Component | First version | Reuse |
|---|---|---|
| Sound designer | Adjust pitch, attack, decay, volume and rests. Preview a dry wooden tap, two-note confirmation, completion chord and water drop. Export deterministic PCM WAV and a versioned JSON recipe. | WAV works outside Apple projects. Keep synthesis independent of audio session ownership. |
| Motion presets | Press, settle, reveal and bloom. Record duration, scale, offset, easing and cue time in milliseconds. Use SwiftUI for playback. | SwiftUI adapters suit Apple apps. Other platforms implement the small JSON specification. |
| Preview tool | Local gallery with play, slow preview, replay, mute and reduced motion. Export a selected preset and attribution manifest. | No account, analytics, network, subscriptions or hosted editor. |
| Adım adapter | Connect match, vocabulary reveal and orchid events. Give speech and recording priority. Drop stale cues on navigation or interruption. | App settings, VoiceOver strings, animation preferences and brand assets stay here. |

**First acceptance test.** Play the same recipe in Adım and a blank sample app, and open the exported WAV outside the app. Check no clipping or abrupt cut, no double cues under rapid taps, no audio session changes during listening or recording, correct focus, and no animation replay after relaunch. Keep routine clicks optional and off by default. Measure before adding a runtime.

## Rights and source ledger

Keep original recipes and code separate from imported assets. Retain private reuse rights where you own the work. Decide separately whether to publish a library and under what license. Do not assign a blanket license to third-party files. Avoid bundling Apple system sounds, synthesized voice samples, system symbols, character references or paid exports as generic assets.

| Optional source | Intended use | Status |
|---|---|---|
| [Kenney UI Audio](https://kenney.nl/assets/ui-audio) | Compare short presses and toggles | Pack page lists CC0. Candidate only. |
| [Kenney Interface Sounds](https://kenney.nl/assets/interface-sounds) | Compare confirmations and page turns | Pack page lists CC0. Candidate only. |
| [Kenney Particle Pack](https://kenney.nl/assets/particle-pack) | Rare bloom sparkle textures | Pack page lists CC0. Candidate only. |

[CC0](https://creativecommons.org/publicdomain/zero/1.0/) permits commercial reuse and adaptation. Other rights such as trademarks may remain. Before importing, record filename, author, source URL, date, archive hash, license evidence, changes and redistribution constraints. Inspect archives in isolation, import only needed media and verify offline decoding. No external files were imported for this proposal.
