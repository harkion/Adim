# Stage 1B · isolated speech comparison

2026-12-14 · Codex · **Hold for review**. No third-party code or model installed. Zero paid usage. No production target changes.

## Reproduce from Git root on macOS

```sh
lab=$(mktemp -d)
swiftc -module-cache-path "$lab/cache" Models.swift Audits/speaking/lab/Probe.swift -o "$lab/probe"
"$lab/probe" control
"$lab/probe" apple
```

Control reads synthetic WAV durations and passes known text to the production scorer. All four positive controls passed. Silence represented by empty text and changed sugar instructions were rejected. Dutch normal/slow durations were 3.88/4.94 seconds and English 3.24/4.11. Apple offline recognition skipped all four because authorization or local availability was missing. No permission prompts. No recognition accuracy or latency results yet. Use an authorized disposable test host with NSSpeechRecognitionUsageDescription for Apple runs. The local mode reads one final transcript per clip from stdin in Dutch normal, Dutch slow, English normal, English slow order. It only scores results. Measure engine time separately. Never pipe personal data or save learner transcripts.

## Acquisition gate

- [Argmax v1.1.1 manifest](https://github.com/argmaxinc/argmax-oss-swift/blob/1bbc57cb7fe6410248a685b1c5a3c6d56adc2ed4/Package.swift) declares WhisperKit → ArgmaxCore. MIT, retain license. Keep BUILD_ALL disabled. ArgumentParser is declared for CLI. No binary target or plugin observed in this manifest. Public GitHub advisory API returned an empty list. This does not certify safety.
- [Multilingual tiny](https://huggingface.co/argmaxinc/whisperkit-coreml/tree/0f63a7800b00dd0226abd051b906c246e1907482/openai_whisper-tiny) metadata reports MIT. model.lock records 11 LFS SHA-256 values and 8 Git blob IDs, 76,635,397 bytes before tokenizer, caches and runtime. After approved acquisition run `python3 Audits/speaking/lab/verify.py /path/to/openai_whisper-tiny`. Empty directory rejection tested. Actual bytes unverified.
- Before execution the maintainer must verify source provenance, resolved graph, tokenizer and license notices, check advisories and run a current malware scan. No ClamAV scanner found locally. Review again before trial and each update. Do not fetch models automatically. Observe file and network activity under isolation. Reject unexpected outbound traffic.
- Then connect the local engine, force nl/en separately, and compare identical clips offline with no prompt hints. Follow ../README.md on iPad with consent and ephemeral audio. Record aggregate missing results, incorrect rejections and changed-meaning accepts separately per language. Compare cold start and warm median latency, storage and battery over equal runs. Keep Apple and writing available. Remove the disposable lab and caches after testing. No adoption on changed-meaning regression. Consider VAD only for confirmed clipping.

## Mac baseline after the A1 expansion

Run `bash Audits/speaking/lab/run-mac.sh` from the Git root. It builds a temporary ad hoc signed host with a speech purpose string, uses only the four bundled synthetic clips and removes the host on exit. Only add `--authorize` if you want a system permission prompt when status is undetermined. A denied permission requires review in macOS Privacy & Security → Speech Recognition. The host never requests microphone access or enables network recognition.

On 14 December the control scored 4/4 expected phrases with zero opposite accepts. Recognition permission was denied and both nl-NL and en-GB reported no on-device support in this host. All four Apple samples were missing. No accuracy or latency estimate is possible. Granting permission alone may leave language support unavailable. Recheck on an authorized device before comparing engines. The opposite check uses a changed target against the same transcript, so it only tests scoring discrimination.
