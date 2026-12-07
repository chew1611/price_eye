# migrating to production / troubleshooting groq api request failed

## Issue: "Groq API request failed" when uploading images

This error means the app successfully connected to Groq API, but the API returned an error response (status code != 200). This is different from the "API key not configured" error we fixed earlier.

### Common Causes & Fixes

#### 1. Invalid or Expired API Key 🔑
- **Symptom**: Error includes `401 Unauthorized` or similar
- **Fix**: Verify your key at https://console.groq.com/keys
- Your key: `gsk_your_key_here`
- Make sure to pass it when running:
  ```bash
  flutter run --dart-define=GROQ_API_KEY=gsk_your_key_here
  ```

#### 2. Rate Limiting ⏱️
- **Symptom**: Error includes `429 Too Many Requests`
- **Fix**: 
  - Wait a moment between requests
  - Groq free tier has rate limits
  - Consider adding a small delay in the app or caching results

#### 3. Image Issues 📸
- **Symptom**: Error with `400 Bad Request`
- **Fix**: 
  - Use clear, well-lit product photos
  - Make sure the product is visible and not obscured
  - Recommended: 1600px max width (app already resizes to this)
  - Supported formats: JPG, PNG
  - Avoid: Blurry photos, dark images, multiple products in one frame

#### 4. Groq Service Downtime 🛠️
- **Symptom**: Intermittent errors
- **Fix**: Check Groq status at https://status.groq.com

### How to Test Without Images
You can test the API key validity by running with a simple test:

```bash
flutter run --dart-define=GROQ_API_KEY=gsk_your_key_here
```

Then try uploading a **clear, single-product photo** with good lighting.

### API Key Security ✅
- Your Groq key is now protected in `.gitignore`
- Never commit API keys to version control
- Always use `--dart-define` or environment variables
- The fallback in `api_keys.dart` is for development only

### .gitignore Updated
- Added `.env`, `.local.env`, `**/.env**` to prevent accidental commits
- Already had build outputs excluded
- Your API key constants are in source but meant to be replaced via `--dart-define`