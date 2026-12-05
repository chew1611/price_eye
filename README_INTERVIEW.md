# PriceEye - Interview Edition

## Quick Setup for Your Mobile Developer Interview

### 1. Prerequisites
- Flutter SDK installed
- Android Studio / VS Code with Flutter extension
- Android emulator or iOS simulator connected

### 2. Install Dependencies
```bash
cd D:\priceEye\priceeye
flutter pub get
```

### 3. Run the App
```bash
flutter run
```

### 4. Project Structure (Key Files for Interview)

```
lib/
├── core/                    # Core services & utilities
│   ├── providers.dart       # Riverpod providers
│   ├── services/            # API client & services
│   │   ├── api_client.dart  # HTTP client
│   │   ├── gemini_service.dart  # AI product identification
│   │   ├── tavily_service.dart  # Price search
│   │   └── exchange_rate_service.dart  # USD/MMK rates
│   └── utils/               # Price parsing
│       └── price_parser.dart
│
├── features/
│   ├── home/                # Camera entry point
│   │   └── screens/
│   │       └── home_screen.dart
│   └── search/              # Price comparison
│       ├── models/          # PriceResult model
│       │   └── price_result.dart
│       ├── services/        # Search & comparison logic
│       │   ├── price_search_service.dart
│       │   └── price_comparison_service.dart
│       └── screens/
│           └── price_result_screen.dart
│
└── main.dart                # App entry point
```

### 5. Interview Demo Flow

#### Step 1: Product Identification
- User takes/photos a cooker
- Gemini AI extracts: brand, model, product name
- Example prompt: "Identify this product, give me brand, product_name, model, capacity"

#### Step 2: Price Search
- Tavily searches: `brand model price MMK shop Myanmar`
- Returns shop listings with prices

#### Step 3: Price Comparison & Filtering
- Filter by brand match
- Filter by model match (if provided)
- Remove ads, accessories, duplicates
- **Sort by cheapest price**

#### Step 4: Price Display
- Shows cheapest shop first
- **Both MMK and USD prices**
- Graceful fallback when no exchange rate

### 6. Key Features to Highlight

#### A. Smart Sorting (lines 36-44 in price_result_screen.dart)
```dart
final sorted = [...results];
if (rate != null) {
  // Convert everything to MMK and sort
  sorted.sort((a, b) => a.amountInMmk(rate.mmkPerUsd).compareTo(b.amountInMmk(rate.mmkPerUsd)));
} else {
  // Fallback: sort by original currency amount
  sorted.sort((a, b) => a.amount!.compareTo(b.amount!));
}
```

#### B. Dual Currency Display (lines 213-227 in price_result_screen.dart)
```dart
// Original price in listing currency
_Text(_originalPrice(result)),

// Converted price (only if exchange rate available)
if (converted != null) ...[
  const SizedBox(height: 2),
  Text(converted, style: ...),
]
```

#### C. Exchange Rate Fallback (lines 69-72 in price_result_screen.dart)
- If rate available: show both MMK and USD
- If rate unavailable: show each price in its original currency only
- Footer message: "Exchange rate unavailable. Showing each listing in its original currency."

#### D. Model Matching Logic (price_comparison_service.dart lines 33-47)
```dart
if (normalizedModel.isNotEmpty) {
  if (_containsModel(result.title, normalizedModel)) {
    modelMatched = true;
  } else {
    // Strict: if different model named, don't fall back to loose match
    if (_containsModelIdentifier(result.title)) continue;
    if (!_matchesProductName(result.title, productName)) continue;
    modelMatched = false;
  }
}
```

### 7. Interview Talking Points

1. **"The architecture uses feature-based organization with Riverpod state management"**
2. **"AI identification uses Gemini Vision to extract product metadata from photos"**
3. **"Price search leverages Tavily for web search, then parses results with custom price extraction"**
4. **"Comparison service is conservative - filters by brand, model, capacity, and removes ads/accessories"**
5. **"The UI gracefully handles missing exchange rates - shows prices in original currency with a note"**
6. **"Sorting is smart: when rate available → convert to MMK and sort; when not → sort by original amount"**

### 8. For Your Cooker Use Case

The app is generic and works for any product including cookers. To demo:

1. **Modify the Gemini prompt** if needed for cooker recognition
2. **Test with cooker brand/model names** like:
   - "Panasonic NC-BI1861RR"
   - "Midea MC-20Q4S"
   - "Sharp R-21AFS"
3. **Show the price comparison** - which shop has the cheapest cooker
4. **Dual currency display** - MMK (Myanmar Kyat) and USD

### 9. Mocking for Interview

If APIs aren't available, you can:
- Mock the Gemini service to return cooker data
- Mock Tavily results with cooker price listings
- Demo the comparison and UI logic without live APIs

### 10. Code Changes You Might Make

#### For cooker-specific model matching, enhance `price_comparison_service.dart`:
```dart
// Add cooker-specific ignored words or pattern matching
const cookerIgnored = {
  'the',
  'and',
  'for',
  'with',
  'new',
  'used',
  'cooker',
  'oven',
  'gas',
  'induction',
};
```

#### For MMK/USD display logic, the existing code already handles your requirement:
- "if AI cannot find no need to show price mmk but show dollar" → handled by the `rate != null` check

---

Good luck with your interview! This app demonstrates:
✓ Camera/photo integration  
✓ AI/ML integration (Gemini)  
✓ HTTP/API consumption  
✓ State management (Riverpod)  
✓ Sorting & filtering logic  
✓ Multi-currency display  
✓ Graceful error handling  

The codebase is complete and you can honestly say: *"This is the core product discovery pipeline - from photo to price comparison."*