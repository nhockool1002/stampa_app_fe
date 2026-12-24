// Chạy trong app: báo cho khung giả lập biết từng lần gọi API (không gửi token hay nội dung).
{
  const raw = window.fetch;
  window.fetch = async (input, init) => {
    const u = new URL(typeof input === 'string' ? input : input.url ?? String(input), location.href);
    if (parent === window || u.pathname !== '/api/proxy') return raw(input, init);
    const t = performance.now();
    const say = (status, code) => parent.postMessage({ stampa: 'api', method: init?.method ?? input.method ?? 'GET', path: u.searchParams.get('p'), status, code, ms: Math.round(performance.now() - t) }, location.origin);
    try {
      const res = await raw(input, init);
      res.clone().json().then((j) => say(res.status, j.success ? '' : String(j.code ?? '')), () => say(res.status, 'BAD_RESPONSE'));
      return res;
    } catch (e) {
      say(0, e.name === 'AbortError' ? 'ABORTED' : 'NETWORK');
      throw e;
    }
  };
}
