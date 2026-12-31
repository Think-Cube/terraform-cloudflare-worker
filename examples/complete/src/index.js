export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const cached = await env.CACHE.get(url.pathname);
    if (cached) {
      return new Response(cached, { headers: { "x-cache": "hit" } });
    }
    const body = JSON.stringify({ path: url.pathname, environment: env.ENVIRONMENT });
    await env.CACHE.put(url.pathname, body, { expirationTtl: 300 });
    return new Response(body, { headers: { "content-type": "application/json", "x-cache": "miss" } });
  },

  async scheduled(controller, env) {
    console.log(`Cron ${controller.cron} ran in ${env.ENVIRONMENT}`);
  },
};
