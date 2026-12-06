# PriceEye Worker

This backend keeps the Tavily key out of the APK and runs image identification.

## What it uses
- **Image identification:** Groq Vision API (free tier) via `GROQ_API_KEY`
- **Shop/listing search:** Tavily via `TAVILY_API_KEY`
- **Exchange rate:** open.er-api.com (no key)

## Routes

| Method | Path | Purpose |
| --- | --- | --- |
| `POST` | `/identify` | Identify product from image (Groq vision model) |
| `POST` | `/search` | Tavily listing search |
| `GET` | `/rate` | USD -> MMK rate from open.er-api.com |

## Setup

```bash
npm install
npx wrangler login
npx wrangler secret put GROQ_API_KEY
npx wrangler secret put TAVILY_API_KEY
npx wrangler deploy
```

`wrangler deploy` prints the Worker URL. Pass it to the Flutter build:

```bash
PRICEEYE_API_BASE=https://priceeye-api.<subdomain>.workers.dev \
  ./tool/build_apk.sh
```

## Local development

```bash
npx wrangler dev --local
```

For secrets locally, create `.dev.vars` (ignored by git):

```text
GROQ_API_KEY=...
TAVILY_API_KEY=...
```

Then run the app against `http://10.0.2.2:8787` on the Android emulator or
`http://localhost:8787` on macOS/web.

## Groq key
Create a free API key at https://console.groq.com/keys and set it as `GROQ_API_KEY`.

## Request/response shapes

### `POST /identify`

```json
{
  "imageBase64": "...",
  "mimeType": "image/jpeg",
  "userMessage": "optional detail"
}
```

Response:

```json
{
  "brand": "Samsung",
  "product_name": "Galaxy A54",
  "model": "SM-A546E",
  "capacity": "128GB",
  "confidence": "high"
}
```

### `POST /search`

```json
{ "query": "Samsung Galaxy A54 SM-A546E Myanmar price MMK shop" }
```

### `GET /rate`

```json
{
  "base": "USD",
  "quote": "MMK",
  "rate": 4500,
  "source": "open.er-api.com",
  "updatedAt": "2026-12-01T00:02:31.000Z"
}
```

## Tests

```bash
node --test
```
