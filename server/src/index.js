// Groq vision API (free tier, OpenAI-compatible). Works well as a Gemini alternative.
const GROQ_URL = 'https://api.groq.com/openai/v1/chat/completions';
const GROQ_MODEL = 'meta-llama/llama-4-scout-17b-16e-instruct';
const TAVILY_URL = 'https://api.tavily.com/search';
const RATE_URL = 'https://open.er-api.com/v6/latest/USD';

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
};

const IDENTIFY_PROMPT = `You identify products from a photo for a price comparison app.
Return ONLY a JSON object with exactly these keys:
{
  "brand": "the manufacturer/brand, or an empty string",
  "product_name": "the product name without the brand, or an empty string",
  "model": "the model number printed on the product or packaging, or an empty string",
  "capacity": "storage/size such as 128GB when clearly visible, or an empty string",
  "confidence": "high, medium, or low"
}
Do not invent a model number. If the photo is unclear, use empty strings and set confidence to "low".`;

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }

    try {
      if (url.pathname === '/identify' && request.method === 'POST') {
        return await handleIdentify(request, env);
      }
      if (url.pathname === '/search' && request.method === 'POST') {
        return await handleSearch(request, env);
      }
      if (url.pathname === '/rate' && request.method === 'GET') {
        return await handleRate();
      }
      return json({ error: 'Route not found.' }, 404);
    } catch (error) {
      const message =
        error instanceof Error ? error.message : 'Unexpected server error.';
      return json({ error: message }, 500);
    }
  },
};

async function handleIdentify(request, env) {
  if (!env.GROQ_API_KEY) {
    return json({ error: 'GROQ_API_KEY is not configured.' }, 500);
  }

  const body = await readJson(request);
  if (body instanceof Response) return body;

  const imageBase64 = cleanString(body.imageBase64);
  const mimeType = cleanString(body.mimeType) || 'image/jpeg';
  const userMessage = cleanString(body.userMessage);

  if (!imageBase64) {
    return json({ error: 'An image is required.' }, 400);
  }

  const prompt = userMessage
    ? `${IDENTIFY_PROMPT}\n\nThe user added: ${userMessage}`
    : IDENTIFY_PROMPT;

  const groqResponse = await fetch(GROQ_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${env.GROQ_API_KEY}`,
    },
    body: JSON.stringify({
      model: GROQ_MODEL,
      messages: [
        {
          role: 'user',
          content: [
            { type: 'text', text: prompt },
            {
              type: 'image_url',
              image_url: { url: `data:${mimeType};base64,${imageBase64}` },
            },
          ],
        },
      ],
      temperature: 0.1,
      max_tokens: 300,
    }),
  });

  if (!groqResponse.ok) {
    const detail = await readError(groqResponse);
    return json(
      {
        error: detail
          ? `Image identification failed: ${detail}`
          : 'Image identification failed.',
      },
      502,
    );
  }

  const data = await groqResponse.json();
  const text = extractAiText(data);
  const product = parseJsonObject(text);

  if (!product) {
    return json(
      { error: 'Could not identify the product from this photo. Try a clearer image.' },
      502,
    );
  }

  return json({
    brand: cleanString(product.brand),
    product_name: cleanString(
      product.product_name ?? product.productName ?? product.name,
    ),
    model: cleanString(product.model),
    capacity: cleanString(product.capacity),
    confidence: cleanString(product.confidence) || 'medium',
  });
}

async function handleSearch(request, env) {
  if (!env.TAVILY_API_KEY) {
    return json({ error: 'TAVILY_API_KEY is not configured.' }, 500);
  }

  const body = await readJson(request);
  if (body instanceof Response) return body;

  const query = cleanString(body.query);
  if (!query) {
    return json({ error: 'A search query is required.' }, 400);
  }

  const tavilyResponse = await fetch(TAVILY_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${env.TAVILY_API_KEY}`,
    },
    body: JSON.stringify({
      api_key: env.TAVILY_API_KEY,
      query,
      search_depth: 'advanced',
      include_answer: false,
      max_results: 10,
    }),
  });

  if (!tavilyResponse.ok) {
    const detail = await readError(tavilyResponse);
    return json(
      {
        error: detail
          ? `Tavily request failed: ${detail}`
          : 'Tavily request failed.',
      },
      502,
    );
  }

  const data = await tavilyResponse.json();
  const results = Array.isArray(data.results) ? data.results : [];

  return json({
    results: results.map((result) => ({
      title: cleanString(result.title),
      url: cleanString(result.url),
      content: cleanString(result.content),
      published_date: cleanString(result.published_date),
      score: typeof result.score === 'number' ? result.score : 0,
    })),
  });
}

async function handleRate() {
  const response = await fetch(RATE_URL, {
    headers: { Accept: 'application/json' },
  });

  if (!response.ok) {
    return json({ error: 'The exchange rate service is unavailable.' }, 502);
  }

  const data = await response.json();
  const rate = data?.rates?.MMK;
  if (typeof rate !== 'number' || !Number.isFinite(rate) || rate <= 0) {
    return json({ error: 'The exchange rate response was missing MMK.' }, 502);
  }

  const updatedAt = parseDate(
    data.time_last_update_utc ?? data.time_last_update_unix,
  );

  return json(
    {
      base: 'USD',
      quote: 'MMK',
      rate,
      source: 'open.er-api.com',
      updatedAt,
    },
    200,
    { 'Cache-Control': 'public, max-age=3600' },
  );
}

async function readJson(request) {
  try {
    const body = await request.json();
    if (!body || typeof body !== 'object' || Array.isArray(body)) {
      return json({ error: 'The request body must be a JSON object.' }, 400);
    }
    return body;
  } catch {
    return json({ error: 'The request body must be valid JSON.' }, 400);
  }
}

function extractAiText(data) {
  if (typeof data === 'string') return data.trim();
  if (!data || typeof data !== 'object') return '';

  // Groq/OpenAI-style chat completion response.
  const choice = data?.choices?.[0]?.message?.content;
  if (typeof choice === 'string') return choice.trim();

  // Fallback shapes.
  if (typeof data.response === 'string') return data.response.trim();
  if (typeof data.result === 'string') return data.result.trim();

  return '';
}

function parseJsonObject(text) {
  if (!text) return null;

  const withoutFence = text
    .replace(/^```(?:json)?\s*/i, '')
    .replace(/\s*```$/i, '')
    .trim();

  const candidates = [withoutFence];
  const firstBrace = withoutFence.indexOf('{');
  const lastBrace = withoutFence.lastIndexOf('}');
  if (firstBrace !== -1 && lastBrace > firstBrace) {
    candidates.push(withoutFence.slice(firstBrace, lastBrace + 1));
  }

  for (const candidate of candidates) {
    try {
      const parsed = JSON.parse(candidate);
      if (parsed && typeof parsed === 'object' && !Array.isArray(parsed)) {
        return parsed;
      }
    } catch {
      // Try the next candidate.
    }
  }
  return null;
}

function parseDate(value) {
  if (typeof value === 'number' && Number.isFinite(value)) {
    return new Date(value * 1000).toISOString();
  }
  if (typeof value === 'string') {
    const parsed = new Date(value);
    if (!Number.isNaN(parsed.getTime())) return parsed.toISOString();
  }
  return new Date().toISOString();
}

async function readError(response) {
  try {
    const data = await response.json();
    return cleanString(data?.error?.message ?? data?.error ?? data?.detail);
  } catch {
    return '';
  }
}

function cleanString(value) {
  return typeof value === 'string' ? value.trim() : '';
}

function json(data, status = 200, extraHeaders = {}) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      'Content-Type': 'application/json',
      ...CORS_HEADERS,
      ...extraHeaders,
    },
  });
}
