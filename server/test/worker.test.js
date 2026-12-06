import assert from 'node:assert/strict';
import test from 'node:test';

import worker from '../src/index.js';

const env = {
  GROQ_API_KEY: 'groq-test-key',
  TAVILY_API_KEY: 'tavily-test-key',
};

function jsonResponse(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

function request(path, { method = 'GET', body } = {}) {
  return new Request(`https://priceeye.test${path}`, {
    method,
    headers: body ? { 'Content-Type': 'application/json' } : undefined,
    body: body ? JSON.stringify(body) : undefined,
  });
}

async function withFetch(fakeFetch, run) {
  const original = globalThis.fetch;
  globalThis.fetch = fakeFetch;
  try {
    return await run();
  } finally {
    globalThis.fetch = original;
  }
}

test('GET /rate parses the open.er-api.com payload', async () => {
  const response = await withFetch(
    async (url) => {
      assert.equal(url, 'https://open.er-api.com/v6/latest/USD');
      return jsonResponse({
        result: 'success',
        time_last_update_utc: 'Tue, 01 Dec 2026 00:02:31 +0000',
        rates: { MMK: 4500 },
      });
    },
    () => worker.fetch(request('/rate'), env),
  );

  assert.equal(response.status, 200);
  assert.equal(response.headers.get('Access-Control-Allow-Origin'), '*');
  assert.equal(response.headers.get('Cache-Control'), 'public, max-age=3600');

  const data = await response.json();
  assert.deepEqual(data, {
    base: 'USD',
    quote: 'MMK',
    rate: 4500,
    source: 'open.er-api.com',
    updatedAt: '2026-12-01T00:02:31.000Z',
  });
});

test('GET /rate rejects a payload without MMK', async () => {
  const response = await withFetch(
    async () => jsonResponse({ rates: { USD: 1 } }),
    () => worker.fetch(request('/rate'), env),
  );

  assert.equal(response.status, 502);
  assert.equal((await response.json()).error, 'The exchange rate response was missing MMK.');
});

test('POST /search requires TAVILY_API_KEY', async () => {
  const response = await worker.fetch(
    request('/search', { method: 'POST', body: { query: 'phone' } }),
    {},
  );

  assert.equal(response.status, 500);
  assert.equal((await response.json()).error, 'TAVILY_API_KEY is not configured.');
});

test('POST /search calls Tavily and returns listing fields', async () => {
  const response = await withFetch(
    async (url, init) => {
      assert.equal(url, 'https://api.tavily.com/search');
      assert.equal(init.method, 'POST');
      assert.equal(init.headers.Authorization, 'Bearer tavily-test-key');

      const body = JSON.parse(init.body);
      assert.equal(body.query, 'Samsung Galaxy A54 price MMK');
      assert.equal(body.api_key, 'tavily-test-key');

      return jsonResponse({
        results: [
          {
            title: 'Samsung Galaxy A54 128GB',
            url: 'https://shop.example/a54',
            content: 'Now 1,500,000 MMK',
            published_date: '2026-12-01',
            score: 0.92,
            ignored: true,
          },
        ],
      });
    },
    () =>
      worker.fetch(
        request('/search', {
          method: 'POST',
          body: { query: 'Samsung Galaxy A54 price MMK' },
        }),
        env,
      ),
  );

  assert.equal(response.status, 200);
  assert.deepEqual((await response.json()).results, [
    {
      title: 'Samsung Galaxy A54 128GB',
      url: 'https://shop.example/a54',
      content: 'Now 1,500,000 MMK',
      published_date: '2026-12-01',
      score: 0.92,
    },
  ]);
});

test('POST /identify requires GROQ_API_KEY', async () => {
  const response = await worker.fetch(
    request('/identify', {
      method: 'POST',
      body: { imageBase64: 'AQID', mimeType: 'image/png' },
    }),
    {},
  );

  assert.equal(response.status, 500);
  assert.equal((await response.json()).error, 'GROQ_API_KEY is not configured.');
});

test('POST /identify sends image to Groq and parses JSON response', async () => {
  const response = await withFetch(
    async (url, init) => {
      assert.equal(url, 'https://api.groq.com/openai/v1/chat/completions');
      assert.equal(init.method, 'POST');
      assert.equal(init.headers.Authorization, 'Bearer groq-test-key');

      const body = JSON.parse(init.body);
      assert.equal(body.model, 'meta-llama/llama-4-scout-17b-16e-instruct');
      const content = body.messages[0].content;
      assert.equal(content[0].text.includes('Which model is this?'), true);
      assert.deepEqual(content[1].image_url, {
        url: 'data:image/png;base64,AQID',
      });

      return jsonResponse({
        choices: [
          {
            message: {
              content:
                '```json\n{"brand":"Samsung","product_name":"Galaxy A54","model":"SM-A546E","capacity":"128GB","confidence":"high"}\n```',
            },
          },
        ],
      });
    },
    () =>
      worker.fetch(
        request('/identify', {
          method: 'POST',
          body: {
            imageBase64: 'AQID',
            mimeType: 'image/png',
            userMessage: 'Which model is this?',
          },
        }),
        env,
      ),
  );

  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), {
    brand: 'Samsung',
    product_name: 'Galaxy A54',
    model: 'SM-A546E',
    capacity: '128GB',
    confidence: 'high',
  });
});

test('POST /identify rejects an empty image', async () => {
  const response = await worker.fetch(
    request('/identify', {
      method: 'POST',
      body: { imageBase64: '', mimeType: 'image/png' },
    }),
    env,
  );

  assert.equal(response.status, 400);
  assert.equal((await response.json()).error, 'An image is required.');
});

test('unknown routes return a JSON 404', async () => {
  const response = await worker.fetch(request('/missing'), env);
  assert.equal(response.status, 404);
  assert.equal((await response.json()).error, 'Route not found.');
});

test('OPTIONS preflight is handled', async () => {
  const response = await worker.fetch(
    request('/search', { method: 'OPTIONS' }),
    env,
  );

  assert.equal(response.status, 204);
  assert.equal(response.headers.get('Access-Control-Allow-Origin'), '*');
});
