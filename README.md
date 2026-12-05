# PriceEye

A small Flutter MVP: photograph a product, identify it with Gemini, search
public listings with Tavily, and show verified shop prices in MMK and USD.

## One-time deployment

The app never contains the Gemini or Tavily keys. They live in Cloudflare
Worker secrets.

```bash
cd server
npm install
npx wrangler login

# Paste each key when prompted.
npx wrangler secret put GEMINI_API_KEY
npx wrangler secret put TAVILY_API_KEY

npx wrangler deploy
```

Wrangler prints a URL such as:

```text
https://priceeye-api.<subdomain>.workers.dev
```

Keep that URL. It is the only value needed by the final APK build.

## Build the final APK

The Worker URL is baked into the APK at build time. The build script requires
an `https://` URL so a release build cannot accidentally point at localhost.

```bash
PRICEEYE_API_BASE=https://priceeye-api.<subdomain>.workers.dev \
  ./tool/build_apk.sh
```

Output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Install it on an Android phone:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

To change the Worker URL later, rerun the build script with the new URL. No
Flutter source change is needed.

> The current project uses the default debug signing key so the APK can be
> installed directly. It is suitable for a portfolio demo, not Play Store
> distribution.

## Local development

```bash
cd server
npm install
npx wrangler dev --local

# Another terminal, from the project root:
flutter run --dart-define=PRICEEYE_API_BASE=http://10.0.2.2:8787
```

`10.0.2.2` is the Android emulator's host alias. For macOS/web use
`http://localhost:8787`.

## Worker routes

| Method | Path | Purpose |
| --- | --- | --- |
| `POST` | `/identify` | Gemini product recognition |
| `POST` | `/search` | Tavily listing search |
| `GET` | `/rate` | USD → MMK rate from open.er-api.com |

See [`server/README.md`](server/README.md) for Worker details.

## Verification

```bash
flutter analyze
flutter test
cd server && node --test
```

With Flutter 3.50, `flutter analyze` reports SDK deprecation infos for
`material.dart` and `useMaterial3`; these are framework migration notices.
The Flutter and Worker test suites should pass.

## Troubleshooting

- **"Could not reach the PriceEye server."** Check that the APK was built with
  the deployed Worker URL, and that the Worker is deployed.
- **"GEMINI_API_KEY is not configured."** Run
  `npx wrangler secret put GEMINI_API_KEY` in `server/` and redeploy.
- **"TAVILY_API_KEY is not configured."** Do the same for
  `TAVILY_API_KEY`.
- **Exchange rate unavailable.** The result screen still shows the listing's
  original currency; it never invents a conversion.
