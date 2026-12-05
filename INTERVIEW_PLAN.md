# Interview Execution Plan

## Timeline: 15-20 minutes total

### Part 1: Introduction (2 minutes)
- Brief about the app and its purpose
- Tech stack overview
- Your role in building it

### Part 2: Live Demo (8-10 minutes)
#### Demo Flow:

**Step 1: Camera Interface**
- Navigate to HomeScreen
- Tap "Take a photo"
- Select a cooker image (have 2-3 ready)
- Watch AI identify the product

**Step 2: Price Search Results**
- Wait for Tavily search results
- Show how listings appear
- Point out the filtering happening

**Step 3: Price Comparison**
- Show the verified & sorted results
- Highlight the cheapest shop
- Explain the model matching logic

**Step 4: Dual Currency Display**
- Show MMK and USD prices
- Demonstrate with and without exchange rate
- Point out the fallback behavior

### Part 3: Code Walkthrough (3-5 minutes)
Focus on these key areas:

1. **Gemini Service** - How AI identification works
2. **Price Comparison Service** - Filtering & sorting logic  
3. **Price Result Screen** - UI display & currency conversion
4. **Exchange Rate Handling** - Graceful degradation

### Part 4: Q&A (2-3 minutes)
- Architecture questions
- Technical decisions
- Potential improvements

---

## Demo Scenarios to Prepare

### Scenario 1: Cooker with Model Number
- Input: "Panasonic NC-BI1861RR cooker"
- Expected: Model-matched results, cheapest first

### Scenario 2: Cooker Without Model
- Input: "Midea induction cooker"
- Expected: Product-name matched, modelMatched=false

### Scenario 3: No Exchange Rate
- Mock the rate fetch to fail
- Show: prices in original currency + footer message

### Scenario 4: Mixed Currencies
- Some listings in MMK, some in USD
- Show: smart sorting converts everything

---

## Key Code Reference Locations

| Feature | File | Lines |
|---------|------|-------|
| AI Identification | `gemini_service.dart` | All |
| Price Search Query | `price_search_service.dart` | 21-33 |
| Model Matching Logic | `price_comparison_service.dart` | 33-47 |
| Sorting Logic | `price_result_screen.dart` | 36-44 |
| Original Price Display | `price_result_screen.dart` | 249-260 |
| Converted Price (USD→MMK) | `price_result_screen.dart` | 262-273 |
| Exchange Rate Fallback | `price_result_screen.dart` | 69-72 |
| Dedupation Logic | `price_comparison_service.dart` | 175-199 |

---

## Potential Interview Questions & Prep

### Technical Questions:
1. **"Why Riverpod?"** → Provider composition, testability, compile-time safety
2. **"How does the price parsing work?"** → RegEx patterns for MMK/USD, context rejection
3. **"What if the AI misidentifies the product?"** → Graceful handling, still search by product name
4. **"How would you handle out-of-stock listings?"** → Could add `availability` field filtering
5. **"Explain the dedupation strategy"** → URL key + title key comparison, prefer MMK listings

### Behavioral/Design Questions:
6. **"Why show both MMK and USD?"** → Primary market is Myanmar, but USD useful for comparison
7. **"Why sort by MMK when rate available?"** → Local market pricing makes most sense for users
8. **"What would you improve for production?"** → Caching, offline support, user preferences

### Scenario-Based:
9. **"The exchange rate API is down - how does the app behave?"** → Shows prices in original currency, displays notice
10. **"A user searches for a very new cooker model with no online listings"** → Empty results state, friendly message

---

## Quick Reference: App Behavior

| Condition | UI Behavior |
|-----------|-------------|
| Rate available | Sort by MMK, show both $ and MMK |
| Rate unavailable | Sort by original currency, show only original + notice |
| No price found | `_EmptyResults` widget |
| Model matched | Highlighted in results |
| No model match | Still shows results, modelMatched=false |

---

## Post-Interview Follow-up

### If They Ask About Extensions:
1. **"Local shop integration"** → Add GPS-based shop filtering
2. **"User price history"** → Add local storage/DB
3. **"Barcode scanning"** → Add barcode_scan2 package
4. **"Price drop notifications"** → Background service + Firebase

### If They Ask About Challenges:
- "AI identification accuracy" → Use better prompts, multiple attempts
- "Exchange rate reliability" → Cache with fallback, show source
- "Search result quality" → Refine Tavily queries, add user feedback loop

---

## Preparation Checklist

- [ ] Run `flutter pub get` successfully
- [ ] Test `flutter run` on emulator/device
- [ ] Have 2-3 cooker image ready (or product photos)
- [ ] Review the 4 key files listed above
- [ ] Prepare 2-3 minutes talking about each major component
- [ ] Think about 1-2 improvements you'd make
- [ ] Know why each technology choice was made

---

Good luck! Remember: **They're evaluating your thought process, not just the code.** Explain your decisions, and be honest about trade-offs.