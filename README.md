# PriceEye

A small Flutter MVP: photograph/upload a product image, identify it with AI, search
public listings, and show cheaper shop prices in MMK and USD.

## Recommended AI (free, easy for Myanmar): Groq

This project now uses **Groq Vision** for image identification (free tier, OpenAI-compatible API).
- Get a free key: https://console.groq.com/keys
- Set it as `GROQ_API_KEY` in the server.

> Note: the server code is a Cloudflare Worker (`server/`). If Cloudflare/VPN is difficult in Myanmar,
> you can still run it locally for a portfolio demo (`wrangler dev --local`) or deploy the same logic
> to another Node host later. The app only needs the `PRICEEYE_API_BASE` URL.

## One-time deployment (Cloudflare Worker)

```bash
cd server
npm install
npx wrangler login

# Paste each key when prompted.
npx wrangler secret put GROQ_API_KEY
npx wrangler secret put TAVILY_API_KEY

npx wrangler deploy
```

Wrangler prints a URL such as:

```text
https://priceeye-api.<subdomain>.workers.dev
```

## Build the final APK

```bash
PRICEEYE_API_BASE=https://priceeye-api.<subdomain>.workers.dev \
  ./tool/build_apk.sh
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Local development

```bash
cd server
npm install
# create .dev.vars with GROQ_API_KEY and TAVILY_API_KEY
npx wrangler dev --local

# Another terminal, from the project root:
flutter run --dart-define=PRICEEYE_API_BASE=http://10.0.2.2:8787
```

## Worker routes

| Method | Path | Purpose |
| --- | --- | --- |
| `POST` | `/identify` | Product recognition (Groq vision) |
| `POST` | `/search` | Tavily listing search |
| `GET` | `/rate` | USD -> MMK rate from open.er-api.com |

## Verification

```bash
flutter analyze
flutter test
cd server && node --test
```

## Troubleshooting

- **"Could not reach the PriceEye server."** Check `PRICEEYE_API_BASE` / Worker URL.
- **"GROQ_API_KEY is not configured."** Run `npx wrangler secret put GROQ_API_KEY` in `server/` and redeploy.
- **"TAVILY_API_KEY is not configured."** Run `npx wrangler secret put TAVILY_API_KEY` in `server/` and redeploy.
- **Exchange rate unavailable.** The result screen still shows the listing's original currency; it never invents a conversion.
