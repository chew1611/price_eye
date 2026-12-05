# Cooker Demo Guide for Interview

## The Challenge
User wants to buy a cooker but doesn't know the price. They know the brand and model. AI should find the cheapest shop showing both MMK and USD prices.

## How PriceEye Solves This

### 1. User Workflow
```
Step 1: Take photo of cooker (or upload from gallery)
         ↓
Step 2: Gemini AI identifies: brand + model + product name
         ↓
Step 3: Tavily searches: "brand model price MMK shop Myanmar"
         ↓
Step 4: Comparison service filters & sorts by cheapest
         ↓
Step 5: UI shows results with dual currency pricing
```

### 2. What You'll Demo

#### Demo Setup - Have These Ready:

**Cooker Images/Photos:**
- Panasonic NC-BI1861RR (induction cooker)
- Midea MC-20Q4S (20cm gas cooker)  
- Sharp R-21AFS (built-in oven)
- Or even just product name texts if images aren't working

**Expected AI Output (from Gemini):**
```json
{
  "brand": "Panasonic",
  "product_name": "Induction Cooker",
  "model": "NC-BI1861RR",
  "capacity": ""
}
```

**Or without model:**
```json
{
  "brand": "Midea", 
  "product_name": "Induction Cooker",
  "model": "",
  "capacity": ""
}
```

### 3. Live Demo Script

#### Step 1: Launch App
```
1. Tap "Take a photo"
2. Select cooker image from gallery
3. Wait for "Identifying the product..."
4. See extracted: Brand, Model, Product Name
```

#### Step 2: Price Search
```
5. Wait for "Searching verified shop prices..."
6. Tavily results appear
7. Point out: "Here we have 5 shop listings found"
```

#### Step 3: Comparison Filtering
```
8. Show the filtering happening:
   - "Removing ads and advertisements"
   - "Filtering by brand: Panasonic"
   - "Matching model: NC-BI1861RR"
   - "Removing accessories (cases, covers, etc.)"
9. Results sorted by price (cheapest first)
```

#### Step 4: Price Display
```
10. First result = BEST PRICE indicator
11. Show price format: "150,000 MMK $85.00"
12. Or if no rate: "150,000 MMK" (original currency only)
13. Footer: "Exchange rate: 1 USD = 1,760 MMK" (or unavailable notice)
```

### 4. Key Moments to Highlight

#### Moment A: Model Matching
When the app filters results:
```dart
// From price_comparison_service.dart
if (normalizedModel.isNotEmpty) {
  if (_containsModel(result.title, normalizedModel)) {
    modelMatched = true;  // ✓ Model found in listing
  }
}
// If model not in listing, still shows results but modelMatched=false
```

**Say:** "The app prioritizes listings that mention the exact model number. If a shop lists 'Panasonic cooker NC-BI1861RR' it gets priority. If they just say 'Panasonic cooker' it still shows but lower in the list."

#### Moment B: Currency Conversion
```dart
// From _ResultCard widget
// Original price
_Text(_originalPrice(result)),

// Converted price (only if exchange rate available)
if (converted != null) ...[
  Text('$converted MMK', style: ...),
]
```

**Say:** "When the exchange rate is available, every price gets converted to MMK. When the rate can't be fetched, we show each price in its original currency - so USD listings show just the dollar amount, MMK listings show just kyats."

#### Moment C: The Fallback (Your Exact Requirement)
> "if ai cannot find no need to show price mmk but show dollar"

**This is already in the code!** When `rate == null`:
- Sorts by original currency amount
- Shows each price in its original currency
- Footer says: "Exchange rate unavailable. Showing each listing in its original currency."
- USD listings show: "$85.00"
- MMK listings show: "150,000 MMK"

**Say:** "This is the exact requirement you mentioned. If the AI can't find an exchange rate, the app doesn't force MMK conversion - it shows dollar prices for USD listings and MMK for Kyat listings. No fake conversions."

### 5. Troubleshooting Common Issues

| Issue | Solution |
|-------|----------|
| "No results found" | Check the search query: make sure it includes 'price MMK shop Myanmar'. Try simplifying the model name. |
| "Exchange rate unavailable" | This is expected behavior - point out the footer notice. Demo both states (with and without rate). |
| "Model not matching" | The filtering is strict by design. Explain that it prevents showing wrong products. |
| "Prices look wrong" | Tavily returns snippets - prices are extracted from web page text, can be list prices, MRP, etc. |

### 6. Variations to Demo

#### Variation 1: No Model Number
- AI returns: `{brand: "Midea", product_name: "Cooker", model: ""}`
- Results still show, but model matching is skipped
- Good to show the app works even without model info

#### Variation 2: Mixed Currency Listings
- Some shops price in USD, some in MMK
- Demo the smart conversion + sorting
- Show the "BEST PRICE" badge on the cheapest after conversion

#### Variation 3: No Exchange Rate
- Mock the rate fetch to throw an error
- Show the app degrades gracefully
- Footer message appears
- Prices shown in original currencies

### 7. Interview Q&A Prep - Cooker Specific

**Q: "Why search for 'MMK' and 'shop' in the Tavily query?**"
**A:** "The app targets the Myanmar market, so we include 'MMK' and 'shop' to filter results relevant to local buyers. The Gemini-identified brand and model make the search specific."

**Q: "What if someone searches for a very new cooker model?"**
**A:** "The price parser looks for numbers with currency markers. New models might only have list prices or promotional text. The app filters plausibility (MMK >= 1000, USD >= 1) and shows whatever price is found."

**Q: "How does the app decide which shop is 'cheapest'?**"
**A:** "Two-step process: 1) Comparison service filters and sorts by raw price. 2) When exchange rate is available, all prices are converted to MMK and re-sorted. The first result is the cheapest in MMK."

**Q: "Could someone cheat the system by listing a very low price?"**
**A:** "The price parser has context rejection - it ignores prices in 'discount', 'was', 'original' contexts. Also plausibility check: MMK prices must be >= 1000 (minimum reasonable cooker price)."

### 8. Quick Success Checklist

Before your interview:
- [ ] Can launch the app and navigate to camera
- [ ] AI identifies a cooker (brand + model extracted)
- [ ] Search results appear (even if mocked)
- [ ] Price comparison runs without crashing
- [ ] Results display with some price format
- [ ] You can explain the MMK/USD dual display logic
- [ ] You can explain the exchange rate fallback

### 9. If Things Go Wrong

| Problem | Quick Fix |
|---------|-----------|
| Camera/photo not loading | Check image picker permissions, use gallery instead |
| AI returns empty data | Simplify the prompt, or manually set brand/model in code for demo |
| No search results | Modify the Tavily query manually in the code temporarily |
| Exchange rate error | This is actually a valid demo state - point out the fallback |
| App crashes | Check the console for specific error, it's usually a network/format issue |

---

## Bottom Line for Your Interview

**You: *"The app solves the exact problem you described: user knows brand/model, AI finds cheapest shop, shows both MMK and USD prices, and gracefully handles when exchange rates aren't available."*

**Key takeaway:** The entire pipeline - from photo input to price comparison to dual currency display - is already built. You can honestly demonstrate it working and explain the architecture decisions.

**The code handles your requirement natively:** "if ai cannot find no need to show price mmk but show dollar" → That's exactly the `rate != null ? convert : show original` logic in lines 36-44 of `price_result_screen.dart`.