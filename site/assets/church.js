// Small helpers shared by the website pages. Demo data that staff add in
// staff.html is kept in this browser's localStorage only.
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const store = {
  get(k, d) { try { return JSON.parse(localStorage.getItem('lc-' + k)) ?? d; } catch { return d; } },
  set(k, v) { localStorage.setItem('lc-' + k, JSON.stringify(v)); },
};
const niceDate = (iso, opts = { day: 'numeric', month: 'long' }) =>
  new Date(iso + 'T12:00:00').toLocaleDateString('en-GB', opts);
async function loadJson(url, fallback) {
  try { const r = await fetch(url, { cache: 'no-cache' }); return r.ok ? await r.json() : fallback; } catch { return fallback; }
}
async function loadNews() {
  const base = (await loadJson('data/announcements.json', { items: [] })).items;
  const added = store.get('news', []);
  const removed = new Set(store.get('news-removed', []));
  return [...added, ...base].filter((a) => !removed.has(a.id))
    .sort((a, b) => (b.pin === true) - (a.pin === true) || b.date.localeCompare(a.date));
}
async function loadEvents() {
  const base = (await loadJson('data/events.json', { items: [] })).items;
  return [...store.get('events', []), ...base].sort((a, b) => a.date.localeCompare(b.date));
}
async function loadProgramme() {
  const data = await loadJson('programme.json', { programmes: [] });
  const list = [...(store.get('programmes', [])), ...data.programmes];
  const today = new Date().toISOString().slice(0, 10);
  const sorted = list.sort((a, b) => a.date.localeCompare(b.date));
  return sorted.find((p) => p.date === today) || sorted.find((p) => p.date > today) || sorted[sorted.length - 1];
}
