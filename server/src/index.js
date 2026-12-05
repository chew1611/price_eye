const GEMINI_MODEL = 'gemini-2.0-flash';
const GEMINI_URL =
  `https://generativelanguage.googleapis.com/v1beta/models/${GEMINI_MODEL}:generateContent`;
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
  "capacity": "storage/size such as 128GB when clearly visible, or an empty string"
}
Do not invent a model number. If the photo is unclear, use empty strings and
set "confidence" to "low".`;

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
  if (!env.GEMINI_API_KEY) {
    return json({ error: 'GEMINI_API_KEY is not configured.' }, 500);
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

  const geminiResponse = await fetch(
    `${GEMINI_URL}?key=${encodeURIComponent(env.GEMINI_API_KEY)}`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        contents: [
          {
            role: 'user',
            parts: [
              { text: prompt },
              {
                inline_data: {
                  mime_type: mimeType,
                  data: imageBase64,
                },
              },
            ],
          },
        ],
        generationConfig: {
          temperature: 0.1,
          responseMimeType: 'application/json',
        },
      }),
    },
  );

  if (!geminiResponse.ok) {
    const detail = await readError(geminiResponse);
    return json(
      {
        error: detail
          ? `Gemini request failed: ${detail}`
          : 'Gemini request failed.',
      },
      502,
    );
  }

  const data = await geminiResponse.json();
  const text = extractGeminiText(data);
  const product = parseJsonObject(text);

  if (!product) {
    return json({ error: 'Gemini returned an unreadable product.' }, 502);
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

function extractGeminiText(data) {
  const parts = data?.candidates?.[0]?.content?.parts;
  if (!Array.isArray(parts)) return '';
  return parts
    .map((part) => (typeof part?.text === 'string' ? part.text : ''))
    .join('\n')
    .trim();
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
