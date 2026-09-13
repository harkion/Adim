# Connect Adım to Groq through Render

The connection is: iPhone app → your Render server → Groq. The server is already implemented in `Server/server.py`. You need one Web Service and no database.

## 1. Upload the project

Create a private GitHub repository. Upload the contents of this Adim folder so that `Server/server.py` is visible at the repository root under Server. Do not upload API keys or tokens. If you upload an enclosing folder instead, adjust Render’s Root Directory to the actual path to Server.

## 2. Prepare two different secrets

- In the Groq console, create/copy your API key. Keep it for Render only.
- In Groq Playground, select a chat model available to your account, test a short Turkish message, and copy the exact model ID for `GROQ_MODEL`. Availability and free quotas can change: https://console.groq.com/docs/models
- On your Mac, run this in Terminal to generate the separate app-access token:

```sh
python3 -c 'import secrets; print(secrets.token_urlsafe(32))'
```

Save that result privately. You will enter the SAME token in Render and in Adım. Do not paste either secret into chat or commit it to GitHub.

## 3. Create the Render service

Open the Render dashboard → New → Web Service → connect your GitHub repository.

| Field | Value |
| --- | --- |
| Language/runtime | Python 3 |
| Root Directory | `Server` |
| Build Command | `python3 -m py_compile server.py` |
| Start Command | `python3 server.py` |
| Instance type | Free for testing |
| Health Check Path | `/health` |

Add environment variables in the service settings before deploying:

| Variable | Value |
| --- | --- |
| `GROQ_API_KEY` | Your Groq API key |
| `GROQ_MODEL` | Exact chat model ID tested in your Groq account |
| `ADIM_APP_TOKEN` | Random token generated above, at least 32 characters |
| `ADIM_BIND` | `0.0.0.0` |

Render supplies PORT automatically. There are no Python dependencies to install. Click Create Web Service and wait for deployment to become live. Render manages HTTPS for its service URL. Official instructions: https://render.com/docs/web-services

## 4. Check the server

Open `https://YOUR-SERVICE.onrender.com/health` in your browser. The expected response is `{"status":"ok"}`. This confirms the server is running; it does not test the Groq key or model. The bare homepage may return 404, which is expected.

## 5. Connect the app

Build/run the latest Adım project. Go to **Ayarlar → Kurulum · uygulamayı yöneten kişi için**.

- **Sunucu adresi:** your `https://YOUR-SERVICE.onrender.com` base URL, without `/health` or `/chat`.
- **Uygulama erişim anahtarı:** your `ADIM_APP_TOKEN`, not your Groq key.
- Save, then enable **Çevrim içi öğretmen**.

Open **Öğretmenim → Bana öğret → Derse başla**. Also try a free question such as “Hello ile Hi arasındaki fark nedir?” A generated reply verifies the full app → Render → Groq connection.

## Troubleshooting and upkeep

- First request is slow: Render Free sleeps after 15 idle minutes and takes about a minute to wake. Open /health first, then retry the app if needed. The app waits up to 90 seconds. https://render.com/docs/free
- Access/authentication error: ensure the app token exactly matches Render’s `ADIM_APP_TOKEN`.
- Server is healthy but AI fails: recheck Groq API key, exact model ID, account model access and quota in Groq Console. Health alone cannot verify these.
- Rate limit: wait and retry; this server also limits requests to 15 per minute per running process.
- Changed server code: push to the connected Git branch and check the resulting Render deployment. Changed only Swift app code: rebuild the app in Xcode.
- Keep secrets in Render environment settings. If replacing `ADIM_APP_TOKEN`, also update the app setting.

Progress stays on the device. Groq powers text tutoring here; it does not replace Apple’s voice or speech-recognition services. Test microphone recognition and voice quality on a real iPhone. Free hosting/API quotas are limited, and this server is intended for family prototyping. A live connection has not yet been tested with your account.
