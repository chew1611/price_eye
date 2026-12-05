# PriceEye Worker

The Cloudflare Worker keeps the Gemini and Tavily API keys out of the APK.

## Routes

| Method | Path | Purpose |
| --- | --- | --- |
| `POST` | `/identify` | Gemini product recognition |
| `POST` | `/search` | Tavily listing search |
| `GET` | `/rate` | USD → MMK rate from open.er-api.com |

## Setup

```bash
npm install
npx wrangler login
npx wrangler secret put GEMINI_API_KEY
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
GEMINI_API_KEY=...
TAVILY_API_KEY=...
```

Then run the app against `http://10.0.2.2:8787` on the Android emulator or
`http://localhost:8787` on macOS/web.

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

Response:

```json
{
  "results": [
    {
      "title": "Samsung Galaxy A54 128GB",
      "url": "https://shop.example/a54",
      "content": "Now 1,500,000 MMK",
      "published_date": "2026-12-01",
      "score": 0.91
    }
  ]
}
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

The Worker tests stub `fetch`, so they do not need network access or secrets:

```bash
node --test
```
