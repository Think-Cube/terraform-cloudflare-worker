export default {
  async fetch(request) {
    return new Response(`Hello from ${new URL(request.url).hostname}`, {
      headers: { "content-type": "text/plain; charset=utf-8" },
    });
  },
};
