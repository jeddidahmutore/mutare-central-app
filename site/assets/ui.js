// Colour theme from ?theme= (samples) or the saved choice.
(() => { const t = new URLSearchParams(location.search).get('theme') || document.documentElement.dataset.theme; if (t) document.documentElement.dataset.theme = t; })();
// Gentle reveal-on-scroll and the swipeable segmented toggle.
(() => {
  const els = document.querySelectorAll('.reveal');
  if (!('IntersectionObserver' in window) || matchMedia('(prefers-reduced-motion: reduce)').matches) {
    els.forEach((e) => e.classList.add('in'));
  } else {
    const io = new IntersectionObserver((entries) => entries.forEach((en) => {
      if (en.isIntersecting) { en.target.classList.add('in'); io.unobserve(en.target); }
    }), { rootMargin: '0px 0px -8% 0px' });
    els.forEach((e) => io.observe(e));
  }
  // Close open menus when a link inside is tapped or the page is clicked.
  document.addEventListener('click', (e) => {
    document.querySelectorAll('.nav details[open]').forEach((d) => { if (!d.contains(e.target) || e.target.closest('a')) d.open = false; });
  });
})();

/* Segmented toggle: tap a side, or swipe/drag left and right on it.
   seg(el, ids, current, onChange) */
function segToggle(el, current, onChange) {
  const btns = [...el.querySelectorAll('button')];
  let knob = el.querySelector('.knob');
  if (!knob) { knob = document.createElement('span'); knob.className = 'knob'; el.prepend(knob); }
  const set = (i, fire) => {
    i = Math.max(0, Math.min(btns.length - 1, i));
    btns.forEach((b, k) => b.setAttribute('aria-pressed', k === i));
    knob.style.width = `calc((100% - 10px) / ${btns.length})`;
    knob.style.transform = `translateX(${i * 100}%)`;
    el.dataset.i = i;
    if (fire) onChange(btns[i].dataset.v, i);
  };
  btns.forEach((b, i) => b.onclick = () => set(i, true));
  let x0 = null;
  el.addEventListener('pointerdown', (e) => { x0 = e.clientX; });
  el.addEventListener('pointerup', (e) => {
    if (x0 === null) return;
    const dx = e.clientX - x0; x0 = null;
    if (Math.abs(dx) > 24) set(+el.dataset.i + (dx > 0 ? 1 : -1), true);
  });
  el.addEventListener('keydown', (e) => {
    if (e.key === 'ArrowRight') set(+el.dataset.i + 1, true);
    if (e.key === 'ArrowLeft') set(+el.dataset.i - 1, true);
  });
  set(Math.max(0, btns.findIndex((b) => b.dataset.v === current)), false);
  return { set: (v) => set(btns.findIndex((b) => b.dataset.v === v), false) };
}
