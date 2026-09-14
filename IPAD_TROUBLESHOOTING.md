# iPad voice, microphone and teacher connection

## What the supplied log establishes

The Simulator reports failures decoding Apple's voice catalog and falls back to another voice list. Repeated keyboard haptic-file warnings also come from system services. These logs do not identify the real iPad microphone failure or the Groq provider failure.

The previous strict female-voice filter could leave playback unavailable when no installed voice was identified as female. Female voices remain preferred. An explicit, default-off switch now allows the available system voice if needed; its gender is not guaranteed. Settings cache their displayed voice lists and refresh on return to the app or on demand instead of querying the catalog on each UI redraw.

## Download voices

On the iPad, open Settings → Accessibility → Read & Speak → Voices. On older iPadOS versions the section is called Spoken Content. Select Turkish, Dutch and English, preview a voice, and download it if the download control is shown. Return to Adım → Ayarlar → Ses ve hareket → Ses listesini yenile. You do not need to enable VoiceOver.

Apple instructions: https://support.apple.com/guide/ipad/hear-whats-on-the-screen-or-typed-ipad9a247097/ipados

The slider labelled Sesli okuma hızı controls reading speed, from Yavaş to Doğal. It does not change volume or lesson difficulty.

## Microphone

In device Settings → Privacy & Security, check both Microphone and Speech Recognition permissions for Adım. Start a speaking exercise to request any permission not yet requested. The two permissions are separate. Recording still uses Apple speech recognition; it does not upload recordings to Groq.

The updated app retains the recognizer during recording, uses a play-and-record audio session and lets Apple choose the available recognition service rather than forcing an on-device model. If it fails, the UI now includes a diagnostic domain/code. The real device still needs retesting; these changes do not prove that its permissions, audio input or speech service are working.

## Groq

1. Upload the updated Server/server.py to the connected GitHub repository and redeploy Render. The build/start paths stay the same.
2. Rebuild the app in Xcode.
3. Open Ayarlar → Kurulum → Groq bağlantısını test et. It sends one short sample question using the URL/token already entered in that screen.
4. Read the result: 401 means the app-access token was rejected; 404 means the server path is wrong; Groq authentication/model/empty-response errors identify provider-side categories. Only the updated server can distinguish those categories. Errors never include provider response bodies or secrets.

A live test through the iPad Simulator reached the configured Render service but did not obtain a teacher reply. It did not return the app-token rejection message. The exact provider cause is still unknown with the old deployed server. Health success alone never proves Groq is working.

The server output budget was increased from 600 to 2048 tokens to reduce empty/truncated replies with reasoning models. GPT-OSS 20B/120B requests also use low reasoning effort. The user confirmed openai/gpt-oss-120b. This is a mitigation, not a guarantee for every model, and can use more quota.

## Groq voice support

Groq's documented TTS models currently support English and Arabic, not Turkish and Dutch. The API uses an OpenAI-compatible format; the app is not using ChatGPT's voice API. No cloud voice or recording service was added in this update. https://console.groq.com/docs/text-to-speech

## Layout and validation

Learning screens now center their content and use up to 960 points in regular-width iPad windows instead of the previous 650-point cap, while retaining a compact-width layout. The chat composer follows the same width. The app was built and launched through Xcode on an iPad Pro 11-inch Simulator; the landscape home screen and updated settings were inspected. The five supplied screenshot files were unavailable, so their exact issues remain unverified. Portrait, split-screen, large accessibility text, real microphone and listening quality still require further testing.

All 19 server tests passed, including safe provider-error categories and empty responses.

## September 14 follow-up

The microphone setup button now requests microphone and speech-recognition permission without recording. Both requests run even if one is denied. Existing denials must be changed in device Settings; app code cannot grant permission itself.

Voice pickers now include female voices from every regional variant of the requested language (for example en-US as well as en-GB). Saved app selections are used during playback. Apple Accessibility selections do not automatically change Adım selections. Only voices exposed by Apple’s speech synthesis API can be listed. If unavailable, the existing optional system-voice fallback remains available.

The gateway now distinguishes upstream 401 (groq_key) from 403 (groq_forbidden), trims whitespace on the provider key/model and sends an explicit User-Agent. A 403 may be a model/project restriction or provider access filtering; key rotation is not a guaranteed fix. The app token only authenticates app-to-Render traffic. A real Groq key must be created in Groq Console, not generated with a terminal random-token command. Playground success does not validate the credential configured in Render. Redeploy Server/server.py and rebuild the app for the separate diagnostics.
