# Interview Tips & Best Practices

## General Mindset
- **They want to see how you think**, not just if the code works
- **It's okay to say "I don't know"** - better than faking it
- **Explain trade-offs** - every technical decision has pros/cons
- **Show curiosity** - "I was wondering if we could..." is good

## When Demonstrating the Live App

### Do:
✓ "Here's how the camera identifies the product using Gemini AI"
✓ "The price comparison service filters by brand, model, and removes ads"
✓ "When exchange rates are available, everything converts to MMK and sorts cheapest first"
✓ "If the rate fails, the app shows prices in original currency with a notice"
✓ "Point out the 'BEST PRICE' badge on the cheapest item"
✓ "Explain why we show both MMK and USD (primary market is Myanmar)"

### Don't:
✗ "Um, let me see..." (long pauses)
✗ Pretend something works if it doesn't
✗ Skip explaining the logic
✗ Apologize excessively for things beyond your control

## If Something Goes Wrong

### Scenario 1: App Won't Launch
**Say:** "I'm having an issue with the setup. Let me explain what this app does architecturally..."  
**Then:** Walk through the code structure and flow without running it.

### Scenario 2: AI Returns Empty Results
**Say:** "The AI identification can sometimes struggle with certain product photos. Let me show you the fallback - we can still search by product name alone."  
**Demo:** Navigate to results without identification, or manually set brand/model.

### Scenario 3: No Search Results
**Say:** "The Tavily search might not return results for this specific query. This is actually a great opportunity to discuss search quality improvements."  
**Talk about:** How to refine queries, add fallback strategies, user feedback loops.

### Scenario 4: Exchange Rate Error
**Say:** "The exchange rate service is unavailable - this is actually the exact scenario we built the fallback for. Let me show you how the UI degrades gracefully."  
**Point out:** The footer notice, original currency pricing, no forced conversion.

## Technical Questions - Ready Answers

### Q: "Why Riverpod instead of Provider or Bloc?"
**A:** "Riverpod offers several advantages:
- Compile-time safety (misspelled providers throw at compile time)
- Easy testing (providers can be tested outside widget tree)
- Provider composition (nesting, overriding)
- No BuildContext dependency (can use anywhere)
- Better for our use case: we have multiple independent services (Gemini, Tavily, exchange rates) that need to be consumed differently across screens"

### Q: "Why Tavily for price search instead of Google Custom Search or direct scraping?"
**A:** "Tavily is designed for LLM applications - it returns clean, structured data suitable for AI consumption. Direct scraping is fragile (HTML changes break it), and Google Custom Search has quota limits. Tavily also gives us content snippets we can parse for prices. The trade-off is cost per query, but for an interview app it's reasonable."

### Q: "How does the price parsing work? What if a listing says 'starting at $85'?"
**A:** "The price parser has rejection contexts. 'starting at' is in the _rejectedAfter regex, so it would be ignored. We only accept prices that:
1. Have a currency marker (MMK or USD)
2. Pass plausibility checks (MMK >= 1000, USD >= 1)
3. Aren't in discount/was/original contexts
So 'starting at $85' would be rejected, but '$85.00' in a product price context would be accepted."

### Q: "What does modelMatched mean and why does it matter?"
**A:** "modelMatched is a flag indicating whether the listing's title/text contains the exact model number the user provided. It matters because:
- If user specifies 'NC-BI1861RR', we prioritize listings mentioning that
- If a listing only says 'Panasonic cooker' without the model, it still shows but ranks lower
- This prevents showing completely different products that just happen to have the brand name
The trade-off: strict model matching might exclude valid results, but for an interview app accuracy is prioritized over completeness"

### Q: "How would you improve this for a production app?"
**A (choose one or more):**
- "Caching - exchange rates don't need to fetch every time, search results could be cached"
- "User preferences - let users choose preferred currency, price range"
- "Offline mode - cached search results for intermittent connectivity"
- "Shop ratings/reviews integration"
- "Price history/charts"
- "Push notifications for price drops"
- "Multiple currency support beyond USD/MMK"

### Q: "What's the hardest part of this app?"
**A:** "The price parsing is tricky because web listings have lots of numbers (specifications, weights, voltages) that look like prices but aren't. The context rejection logic (_rejectedBefore/_rejectedAfter) is crucial. Also, the exchange rate dependency - we need to handle the case where the rate service is down gracefully."

### Q: "Why is the app called 'PriceEye'?"
**A:** "The name reflects the core concept: using AI 'vision' (Gemini) to 'eye' or identify products and their prices. It's a play on 'price' + 'eye' - the app gives eyes to see prices."

## Body Language & Delivery

### Do:
- Sit up, make eye contact (through camera if remote)
- Use hand gestures when explaining architecture
- Speak clearly, moderate pace
- It's okay to think aloud: "Let me think about how to explain this..."
- Nod when they're talking

### Don't:
- Read directly from the screen or files
- Cross arms or look disengaged
- Rush through the demo
- Get defensive if they ask critical questions

## Final 2 Minutes

Always finish with:
1. "I'm proud of what this app does - it covers camera integration, AI, HTTP services, state management, and UI logic"
2. "If I had more time, I'd..."
3. "I'm happy to answer any remaining questions"
4. Thank them for their time

## Your Unique Value

Remember: **They're interviewing a mobile developer**, not a backend specialist. Your strengths are:
- ✓ Flutter mobile development
- ✓ API consumption (HTTP, JSON)
- ✓ State management (Riverpod/provider)
- ✓ UI/UX from design to implementation
- ✓ Integrating third-party services (AI, search)
- ✓ Handling edge cases (no network, missing data, currency conversion)

**You've got this!** The app you're working with is solid, and you've prepared thoroughly. Good luck! 🍀