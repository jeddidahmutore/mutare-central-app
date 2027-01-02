/*
 * Payment steps shared by give.html and shop.html.
 *
 * DEMO ONLY: nothing here talks to a bank or a mobile money network. It shows
 * the steps a member would go through. To take real money, the church signs
 * up with a Zambian payment provider and the "processing" step below is
 * replaced by a call to a small server function that holds the provider keys.
 */
const Church = {
  name: 'Lusaka Central SDA Church',
  payee: 'LUSAKA CENTRAL SDA',
  symbols: { ZMW: 'K', USD: '$' },
  // Zambian mobile money. The merchant code is used behind the scenes when the
  // payment request is sent; givers never see or type it.
  // Prefixes are the first three digits of a local number.
  momo: {
    'MTN MoMo': { short: 'MTN', bg: '#FFCB05', fg: '#0B2A6F', prefixes: ['096', '076'], code: '000111 (demo)' },
    'Airtel Money': { short: 'AM', bg: '#E40000', fg: '#fff', prefixes: ['097', '077', '057'], code: '000222 (demo)' },
    'Zamtel Kwacha': { short: 'ZK', bg: '#0A8F3C', fg: '#fff', prefixes: ['095', '075'], code: '000333 (demo)' },
  },
  // DEMO bank accounts: the treasurer replaces these with the real ones.
  banks: [
    { bank: 'Zanaco', accountName: 'Lusaka Central SDA Church', number: '0000 1234 5678 01', branch: 'Cairo Road, Lusaka', currency: 'ZMW' },
    { bank: 'Stanbic Bank Zambia', accountName: 'Lusaka Central SDA Church', number: '9130 0000 1122 33', branch: 'Lusaka Main', currency: 'ZMW' },
    { bank: 'FNB Zambia', accountName: 'Lusaka Central SDA Church', number: '6280 0000 4455', branch: 'Lusaka', currency: 'USD' },
  ],
};

const money = (n, cur = 'ZMW') =>
  (Church.symbols[cur] || '') +
  Number(n).toLocaleString('en-ZM', { minimumFractionDigits: 2, maximumFractionDigits: 2 });

const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

/** 0971234567, +260 97 123 4567, 260971234567 → 0971234567 (or null). */
function localNumber(raw) {
  let d = String(raw).replace(/[^\d+]/g, '');
  if (d.startsWith('+')) d = d.slice(1);
  if (d.startsWith('260')) d = '0' + d.slice(3);
  return /^0\d{9}$/.test(d) ? d : null;
}
const networkOf = (num) => Object.keys(Church.momo).find((k) => Church.momo[k].prefixes.includes(num.slice(0, 3)));
const showNumber = (n) => `${n.slice(0, 4)} ${n.slice(4, 7)} ${n.slice(7)}`;
const mask = (s) => '•••• ' + String(s).replace(/\s/g, '').slice(-4);
const newRef = () => 'LC-' + Math.random().toString(36).slice(2, 8).toUpperCase();

const TICK = '<svg viewBox="0 0 24 24"><path d="M9 16.2 4.8 12l-1.4 1.4L9 19 21 7l-1.4-1.4z"/></svg>';

/**
 * Runs the payment steps inside [el].
 * opts: {amount, currency, purpose, allowCash, onBack, onDone, stepsBefore}
 */
function startPayment(el, opts) {
  const s = { method: opts.method || null, bank: 0, phone: '', name: '', account: '' };
  const totalSteps = (opts.stepsBefore || 0) + 4;
  const bar = (n) => `<div class="steps" aria-hidden="true">${Array.from({ length: totalSteps }, (_, i) =>
    `<span class="${i < (opts.stepsBefore || 0) + n ? 'on' : ''}"></span>`).join('')}</div>`;
  const splitRows = () => (opts.split && opts.split.length > 1 ? opts.split.map((l) => ['&nbsp;&nbsp;' + esc(l.fund), money(l.amount, opts.currency)]) : []);
  const amountLine = `<p class="hint">${esc(opts.purpose)} · <b>${money(opts.amount, opts.currency)}</b></p>`;
  const focusFirst = () => { const f = el.querySelector('input,select,button'); if (f) f.focus({ preventScroll: true }); el.scrollIntoView({ behavior: 'smooth', block: 'start' }); };

  // Step 1: how to pay
  function method() {
    const methods = [
      ...Object.entries(Church.momo).map(([name, m]) => ({ name, dot: `<span class="dot" style="background:${m.bg};color:${m.fg}">${m.short}</span>`, sub: 'Approve with your PIN on your phone' })),
      { name: 'Bank transfer', dot: '<span class="dot" style="background:#0B2A6F;color:#E8B04A">BK</span>', sub: 'Zanaco, Stanbic, FNB' },
      ...(opts.allowCash ? [{ name: 'Cash on collection', dot: '<span class="dot" style="background:#E8B04A;color:#0B2A6F">K</span>', sub: 'Pay at church on Sabbath' }] : []),
    ];
    el.innerHTML = `${bar(1)}<div class="box"><h2>How would you like to pay?</h2>${amountLine}
      <div class="methods" role="group" aria-label="Payment method">${methods.map((m) =>
        `<button type="button" class="method" data-m="${esc(m.name)}" aria-pressed="${s.method === m.name}">${m.dot}${esc(m.name)}<small>${m.sub}</small></button>`).join('')}</div>
      <div class="actions">${opts.onBack ? '<button class="btn btn-ghost" data-back>Back</button>' : ''}
      <button class="btn btn-gold" data-next ${s.method ? '' : 'disabled'}>Continue</button></div></div>`;
    el.querySelectorAll('.method').forEach((b) => b.onclick = () => {
      s.method = b.dataset.m;
      el.querySelectorAll('.method').forEach((x) => x.setAttribute('aria-pressed', x === b));
      el.querySelector('[data-next]').disabled = false;
    });
    el.querySelector('[data-next]').onclick = details;
    const back = el.querySelector('[data-back]'); if (back) back.onclick = opts.onBack;
    focusFirst();
  }

  // Step 2: the member's number or account
  function details() {
    const momo = Church.momo[s.method];
    let body;
    if (momo) {
      body = `<h2>Your ${esc(s.method)} number</h2>${amountLine}
        <label for="p-phone">Phone number</label>
        <input id="p-phone" inputmode="tel" autocomplete="tel" placeholder="e.g. ${momo.prefixes[0]} 123 4567" value="${esc(s.phone)}">
        <div class="err" id="p-phone-err"></div>
        <label for="p-name">Your name</label>
        <input id="p-name" autocomplete="name" placeholder="As it should appear on the receipt" value="${esc(s.name)}">
        <div class="err" id="p-name-err"></div>
        <p class="hint">${esc(s.method)} numbers start with ${momo.prefixes.join(', ')}.</p>`;
    } else if (s.method === 'Bank transfer') {
      const b = Church.banks[s.bank];
      body = `<h2>Pay by bank transfer</h2>${amountLine}
        <label for="p-bank">Church account</label>
        <select id="p-bank">${Church.banks.map((x, i) => `<option value="${i}" ${i === s.bank ? 'selected' : ''}>${esc(x.bank)} (${x.currency})</option>`).join('')}</select>
        <div class="phonebox" id="p-bankbox">${bankBox(b)}</div>
        <label for="p-acc">Your account number</label>
        <input id="p-acc" inputmode="numeric" placeholder="The account you are paying from" value="${esc(s.account)}">
        <div class="err" id="p-acc-err"></div>
        <label for="p-name">Your name</label>
        <input id="p-name" autocomplete="name" value="${esc(s.name)}">
        <div class="err" id="p-name-err"></div>`;
    } else {
      body = `<h2>Pay when you collect</h2>${amountLine}
        <label for="p-name">Your name</label>
        <input id="p-name" autocomplete="name" value="${esc(s.name)}">
        <div class="err" id="p-name-err"></div>
        <label for="p-phone">Phone number</label>
        <input id="p-phone" inputmode="tel" autocomplete="tel" placeholder="So we can call you when it's ready" value="${esc(s.phone)}">
        <div class="err" id="p-phone-err"></div>`;
    }
    el.innerHTML = `${bar(2)}<div class="box">${body}
      <div class="actions"><button class="btn btn-ghost" data-back>Back</button><button class="btn btn-gold" data-next>Continue</button></div></div>`;
    const bankSel = el.querySelector('#p-bank');
    if (bankSel) bankSel.onchange = () => { s.bank = +bankSel.value; el.querySelector('#p-bankbox').innerHTML = bankBox(Church.banks[s.bank]); wireCopy(); };
    wireCopy();
    el.querySelector('[data-back]').onclick = method;
    el.querySelector('[data-next]').onclick = () => {
      const v = (id) => (el.querySelector(id) || {}).value || '';
      const setErr = (id, msg) => { const e = el.querySelector(id); if (e) e.textContent = msg || ''; return !msg; };
      s.name = v('#p-name').trim();
      let ok = setErr('#p-name-err', s.name.length < 2 ? 'Enter your name.' : '');
      if (momo || s.method === 'Cash on collection') {
        const num = localNumber(v('#p-phone'));
        let msg = num ? '' : 'Enter a 10-digit Zambian number, like 0971234567.';
        if (num && momo && !momo.prefixes.includes(num.slice(0, 3))) {
          const other = networkOf(num);
          msg = other ? `That number looks like ${other}. Go back and choose ${other}, or check the number.` : `${s.method} numbers start with ${momo.prefixes.join(', ')}.`;
        }
        ok = setErr('#p-phone-err', msg) && ok;
        if (num) s.phone = num;
      }
      if (s.method === 'Bank transfer') {
        s.account = v('#p-acc').replace(/\s/g, '');
        ok = setErr('#p-acc-err', /^\d{8,16}$/.test(s.account) ? '' : 'Enter your account number (8 to 16 digits).') && ok;
      }
      if (ok) confirm();
      else (el.querySelector('.err:not(:empty)') || {}).previousElementSibling?.focus();
    };
    focusFirst();
  }

  function bankBox(b) {
    return `<b>${esc(b.bank)}</b><br>Account name: ${esc(b.accountName)}<br>Account number: <b>${esc(b.number)}</b>
      <button type="button" class="copy" data-copy="${esc(b.number.replace(/\s/g, ''))}">Copy</button><br>Branch: ${esc(b.branch)} · ${b.currency}`;
  }
  function wireCopy() {
    el.querySelectorAll('[data-copy]').forEach((c) => c.onclick = () => {
      navigator.clipboard?.writeText(c.dataset.copy); c.textContent = 'Copied';
      setTimeout(() => (c.textContent = 'Copy'), 1500);
    });
  }

  // Step 3: check everything
  function confirm() {
    const rows = [['For', esc(opts.purpose)], ...splitRows(), [opts.split && opts.split.length > 1 ? 'Total' : 'Amount', `<b>${money(opts.amount, opts.currency)}</b>`], ['Pay with', esc(s.method)]];
    if (Church.momo[s.method]) rows.push(['From number', showNumber(s.phone)], ['To', Church.name]);
    if (s.method === 'Bank transfer') { const b = Church.banks[s.bank]; rows.push(['From account', mask(s.account)], ['To', `${esc(b.bank)} ${esc(b.number)}`]); }
    if (s.method === 'Cash on collection') rows.push(['Phone', showNumber(s.phone)]);
    rows.push(['Name', esc(s.name)]);
    const label = s.method === 'Cash on collection' ? 'Place order' : `Pay ${money(opts.amount, opts.currency)}`;
    el.innerHTML = `${bar(3)}<div class="box"><h2>Check and confirm</h2>
      <div style="margin-top:10px">${rows.map(([a, b]) => `<div class="row"><span>${a}</span><b>${b}</b></div>`).join('')}</div>
      <div class="actions"><button class="btn btn-ghost" data-back>Back</button><button class="btn btn-gold" data-next>${label}</button></div></div>`;
    el.querySelector('[data-back]').onclick = details;
    el.querySelector('[data-next]').onclick = process;
    focusFirst();
  }

  // Step 4: waiting for the phone or the bank (simulated)
  function process() {
    const ref = newRef();
    if (s.method === 'Cash on collection') return receipt(ref);
    const momo = Church.momo[s.method];
    const msg = momo
      ? `<h2>Check your phone</h2><p class="hint">We sent the payment prompt to <b>${showNumber(s.phone)}</b>.</p>
         <div class="phonebox" style="text-align:left">${esc(s.method)}<br>Pay ${money(opts.amount, opts.currency)} to ${Church.payee}?<br>Ref ${ref}<br>Enter PIN to confirm</div>
         <p class="hint" style="margin-top:12px">Enter your PIN on your phone only. The church will never ask for your PIN on a website or by phone call.</p>`
      : `<h2>Confirming your transfer</h2><p class="hint">Transfer ${money(opts.amount, opts.currency)} from account ${mask(s.account)} to ${esc(Church.banks[s.bank].bank)}, using reference <b>${ref}</b>.</p>`;
    el.innerHTML = `${bar(4)}<div class="box center" aria-live="polite"><div class="spin" role="img" aria-label="Waiting"></div>${msg}
      <p class="hint" style="margin-top:10px">Demo: this finishes by itself in a few seconds.</p></div>`;
    el.scrollIntoView({ behavior: 'smooth', block: 'start' });
    setTimeout(() => receipt(ref), momo ? 4500 : 3500);
  }

  // Done: receipt
  function receipt(ref) {
    const cash = s.method === 'Cash on collection';
    // Demo: keep a copy so the staff pages on this device can show it.
    try {
      const rec = { ref, purpose: opts.purpose, fund: opts.fund || opts.purpose, ...(opts.split ? { split: opts.split } : {}), amount: opts.amount, currency: opts.currency, method: s.method, name: s.name, date: new Date().toISOString().slice(0, 10) };
      const key = opts.items ? 'lc-orders' : 'lc-payments';
      const list = JSON.parse(localStorage.getItem(key) || '[]');
      list.unshift(opts.items ? { ...rec, items: opts.items, status: cash ? 'Unpaid' : 'Paid' } : rec);
      localStorage.setItem(key, JSON.stringify(list.slice(0, 200)));
    } catch (e) { /* storage full or blocked: the receipt still shows */ }
    const when = new Date().toLocaleString('en-ZM', { dateStyle: 'medium', timeStyle: 'short' });
    const rows = [['Reference', `<b>${ref}</b>`], ['For', esc(opts.purpose)], ...splitRows(), [opts.split && opts.split.length > 1 ? 'Total' : 'Amount', `<b>${money(opts.amount, opts.currency)}</b>`], ['Paid with', esc(s.method)],
      ...(Church.momo[s.method] ? [['Number', showNumber(s.phone)]] : []),
      ...(s.method === 'Bank transfer' ? [['From account', mask(s.account)]] : []),
      ['Name', esc(s.name)], ['Date', when], ['Status', cash ? 'Pay when you collect' : 'Received (demo)']];
    el.innerHTML = `<div class="box center" id="receipt"><div class="tick">${TICK}</div>
      <h2>${cash ? 'Order placed' : 'Thank you, payment received'}</h2>
      <p class="hint">${cash ? 'Bring this reference to church on Sabbath.' : 'God bless you. Keep this reference for your records.'}</p>
      <div style="text-align:left;margin-top:14px">${rows.map(([a, b]) => `<div class="row"><span>${a}</span><b>${b}</b></div>`).join('')}</div>
      <p class="hint" style="margin-top:12px">A copy has gone to the church treasurer. Demo receipt: no money has moved.</p>
      <div class="actions no-print"><button class="btn btn-ghost" onclick="print()">Print receipt</button><a class="btn btn-ghost" href="receipts.html?ref=${ref}">My receipts</a><button class="btn btn-gold" data-done>Done</button></div></div>`;
    el.querySelector('[data-done]').onclick = () => (opts.onDone ? opts.onDone() : location.reload());
    el.scrollIntoView({ behavior: 'smooth', block: 'start' });
  }

  if (s.method) details(); else method();
}
