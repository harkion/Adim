# Adım • Tool review before adoption

14 December 2026 · Planning only · No third-party release approved

**Decision.** Start with the existing Apple stack and original assets. No new account, subscription or model download is needed for the proposed first round of speaking, motion or story improvements. Keep all required learning flows usable without a paid provider.

## What was checked

The canonical Xcode project had no remote Swift package references or Package.resolved. This is a baseline for the app, not an inventory of every development tool or server component. I reviewed public project pages, selected manifests, provider restrictions and repository security pages. No candidate was installed, run, scanned or audited at a pinned revision. Public pages can lag private reports. Absence of advisories cannot establish absence of malware.

At review time the following repository security pages displayed no published advisories for their respective repositories. Recheck each selected version and its dependencies before adoption.

[WhisperKit](https://github.com/argmaxinc/argmax-oss-swift/security) · [Silero](https://github.com/snakers4/silero-vad/security) · [whisper.cpp](https://github.com/ggml-org/whisper.cpp/security) · [Rive iOS](https://github.com/rive-app/rive-ios/security) · [Lottie iOS](https://github.com/airbnb/lottie-ios/security) · [Hyperframes](https://github.com/heygen-com/hyperframes/security)

## Decisions by tool

| Candidate | Cost and rights | Exposure and decision |
|---|---|---|
| Apple Speech, AVFoundation, SwiftUI | Existing platform APIs. No additional vendor plan proposed. | SpeechService.swift allows network recognition. [Apple’s setting](https://developer.apple.com/documentation/speech/sfspeechrecognitionrequest/requiresondevicerecognition) matters. Explain possible Apple processing before recording. Keep writing available offline. |
| [WhisperKit](https://github.com/argmaxinc/argmax-oss-swift) and [Whisper](https://github.com/openai/whisper) | MIT open-source implementation and upstream weights. Local inference needs no per-request API purchase. Verify the actual converted model separately. | First candidate for a controlled comparison only. Select the WhisperKit product, inspect the [manifest](https://github.com/argmaxinc/argmax-oss-swift/blob/main/Package.swift) and resolved graph, verify model source, size, hash, offline behavior and storage. Avoid optional server and CLI products. |
| [Silero VAD](https://github.com/snakers4/silero-vad) | MIT. Upstream states no telemetry, keys or registration. | Detects speech boundaries only. Try if pauses or clipping remain a problem. Review each wrapper, model and inference runtime separately. Keep manual stop. |
| [whisper.cpp](https://github.com/ggml-org/whisper.cpp) | MIT. Local inference. | Reserve alternative if WhisperKit misses device targets. Native code and model parsers add review work. No arbitrary model imports. Avoid shipping both engines. |
| [Rive iOS](https://github.com/rive-app/rive-ios) | MIT runtime. [Free exports carry a splash screen](https://rive.app/pricing), with publishing limits and paid removal. | Defer. The [Swift package](https://github.com/rive-app/rive-ios/blob/main/Package.swift) uses a binary target. Prototype Filiz in SwiftUI first. Obtain a cost decision before requiring a branded export. |
| [Lottie iOS](https://github.com/airbnb/lottie-ios) | Apache-2.0 runtime. Animation files and authoring tools have independent terms. | Optional for original, bundled sequences. Review source or the [binary distribution](https://github.com/airbnb/lottie-spm/blob/master/Package.swift). Reject unreviewed remote animations and external asset URLs. |
| [Kenney Interface Sounds](https://kenney.nl/assets/interface-sounds) | This specific pack is CC0. | Shortlist individual audio files if existing cues fall short. Retain the pack license and provenance. Do not copy all Brag assets. Its music has separate attribution requirements. |
| [Hyperframes](https://github.com/heygen-com/hyperframes) | Apache-2.0 project. Hosted services, media and external APIs can cost extra. | Promotional video only. Review package scripts, browser permissions and network calls in an isolated workspace with dummy data. Never make it a lesson dependency. |
| [Kokoro-82M](https://huggingface.co/hexgrad/Kokoro-82M) | Apache-2.0 model card. [Listed voices](https://huggingface.co/hexgrad/Kokoro-82M/blob/main/VOICES.md) omit Dutch and Turkish. | Defer. Synthesis does not assess speech. The [repository](https://huggingface.co/hexgrad/Kokoro-82M/tree/main) includes a .pth file. Avoid untrusted [pickle deserialization](https://huggingface.co/docs/hub/security-pickle). Check voice and runtime rights independently. |
| [ElevenLabs](https://elevenlabs.io/pricing) | Metered service. [Free output has no commercial license](https://help.elevenlabs.io/hc/en-us/articles/13313564601361-Can-I-publish-the-content-I-generate-on-the-platform). Publication conditions and beta exclusions apply. | Stage six only. Verify plan, voice/API eligibility, caching rights, retention and spend cap before generating assets. Send reviewed scripts through authenticated Render only. Keep keys server-side, learner recordings out of TTS and device voices available. |

## Before any trial or release

- [ ] Define the specific problem and the no-dependency baseline. Record the canonical publisher, exact tag and commit, resolved dependencies, model and asset origins, license files and required notices.
- [ ] Compare the release with source, examine build scripts and plugins, verify signatures or published hashes, and scan the exact packages and binaries against current advisories and malware databases. A hash proves file identity only. Stop on unexplained differences, untrusted downloads or unresolved material findings.
- [ ] Use a disposable project without signing secrets, real learner data or production credentials. Observe file access, permissions and outbound hosts during first run, recognition, failure and offline use. Disable undocumented analytics or reject the component.
- [ ] Require a fallback, reversible removal, device performance evidence, update owner and cost ceiling. Recheck rights, security and pricing at each upgrade. Preserve MIT notices and Apache license, applicable NOTICE and change notices when distributing.
- [ ] Record the decision with review date, reviewer, exact artifact hashes, findings, allowed data flows, residual risk and next review. Do not insert credentials, learner recordings or private transcripts into evidence.
