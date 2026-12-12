window.MDMAc = (() => {
  const post = (msg) => window.webkit.messageHandlers.mdmac.postMessage(msg);
  const content = document.getElementById('content');
  let headings = [];
  let active = -1;

  // GitHub-style anchors so links like [x](#my-title) work.
  function slug(text, used) {
    const base = text.trim().toLowerCase().replace(/[^\p{L}\p{N}\s_-]/gu, '').replace(/\s/g, '-');
    let s = base, n = 1;
    while (used.has(s)) s = `${base}-${n++}`;
    used.add(s);
    return s;
  }

  function render(p, keepScroll) {
    const y = window.scrollY;
    const base = document.querySelector('base') || document.head.appendChild(document.createElement('base'));
    base.href = p.base;
    const kind = MDMAcCode.kind(p.name);
    const code = kind && kind !== 'markdown';
    content.classList.toggle('code', !!code);
    if (code) {
      // YAML, TOML, dotenv, Dockerfile…: highlighted source; the sidebar lists keys, variables or stages.
      content.innerHTML = MDMAcCode.html(p.md, kind);
      headings = [...content.querySelectorAll('[data-outline]')];
      post({ type: 'toc', items: headings.map((h) => ({ level: +h.dataset.level, text: h.dataset.outline })) });
    } else {
      const md = MDMAcCode.markdown(p.md, p.name); // no front matter, no MDX imports
      content.innerHTML = marked.parse(md.source, { gfm: true, breaks: md.breaks });

      const used = new Set();
      headings = [...content.querySelectorAll('h1, h2, h3, h4, h5, h6')];
      headings.forEach((h) => { h.id = h.id || slug(h.textContent, used); });
      post({ type: 'toc', items: headings.map((h) => ({ level: +h.tagName[1], text: h.textContent.trim() })) });
    }

    window.scrollTo(0, keepScroll ? y : 0);
    active = -1;
    spy();
  }

  let pinnedUntil = 0; // after a sidebar click, keep that heading selected while scrolling

  function setActive(i) {
    if (i !== active) { active = i; post({ type: 'active', index: i < 0 ? null : i }); }
  }

  function spy() {
    if (Date.now() < pinnedUntil) return;
    const atBottom = window.scrollY > 0 && window.innerHeight + window.scrollY >= document.documentElement.scrollHeight - 2;
    let i = headings.length - 1;
    // A heading is current once it is near the top. Code lines are dense: there, only the top line counts.
    const limit = content.classList.contains('code') ? 40 : 80;
    if (!atBottom) while (i >= 0 && headings[i].getBoundingClientRect().top > limit) i--;
    setActive(i);
  }

  // --- Find -----------------------------------------------------------------
  // Every match is wrapped in <mark class="find">; the one the arrows are on is also "current".
  // A match may run across inline elements ("**Aur**ora"), so it can be several marks.

  const MAX_MARKED = 1000; // a one-letter query in a long file: count them all, mark the first ones
  let hits = [];           // per match, its marks
  let current = -1;

  function clearFind() {
    for (const mark of content.querySelectorAll('mark.find')) mark.replaceWith(...mark.childNodes);
    content.normalize(); // join the text nodes the marks had split
    hits = [];
    current = -1;
  }

  // Marks the matches of `query` (case-insensitive) and returns [how many, which one is current].
  // The current one is the first that isn't above the window; `scroll` brings it into view.
  function find(query, scroll) {
    clearFind();
    const q = query.toLowerCase();
    if (!q) return [0, 0];

    // The text of the document as one string, remembering where each text node starts in it.
    const walker = document.createTreeWalker(content, NodeFilter.SHOW_TEXT, {
      acceptNode: (n) => (/^(STYLE|SCRIPT|TEXTAREA)$/.test(n.parentNode.nodeName) ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT),
    });
    const nodes = [], starts = [];
    let text = '';
    for (let n = walker.nextNode(); n; n = walker.nextNode()) {
      const lower = n.data.toLowerCase();
      nodes.push(n);
      starts.push(text.length);
      text += lower.length === n.data.length ? lower : n.data; // a few letters change length in lower case
    }

    const found = [];
    for (let i = text.indexOf(q); i >= 0; i = text.indexOf(q, i + q.length)) found.push(i);

    // Wrap from the last match to the first, so the offsets still to use stay valid.
    let k = nodes.length - 1;
    for (let m = Math.min(found.length, MAX_MARKED) - 1; m >= 0; m--) {
      const from = found[m], to = from + q.length, marks = [];
      while (starts[k] >= to) k--;
      for (let j = k; j >= 0 && starts[j] + nodes[j].data.length > from; j--) {
        const range = document.createRange();
        range.setStart(nodes[j], Math.max(from - starts[j], 0));
        range.setEnd(nodes[j], Math.min(to - starts[j], nodes[j].data.length));
        const mark = document.createElement('mark');
        mark.className = 'find';
        range.surroundContents(mark);
        marks.unshift(mark);
      }
      hits.unshift(marks);
    }

    if (!hits.length) return [0, 0];
    const visible = hits.findIndex((marks) => marks[0].getBoundingClientRect().bottom > 0);
    setCurrent(visible < 0 ? 0 : visible, scroll);
    return [found.length, current + 1];
  }

  function setCurrent(i, scroll) {
    (hits[current] || []).forEach((mark) => mark.classList.remove('current'));
    current = i;
    hits[current].forEach((mark) => mark.classList.add('current'));
    if (scroll) hits[current][0].scrollIntoView({ block: 'center' });
  }

  // Moves to the next (1) or previous (-1) match, wrapping around. Returns the new position, from 1.
  function findStep(step) {
    if (!hits.length) return 0;
    setCurrent((current + step + hits.length) % hits.length, true);
    return current + 1;
  }

  let ticking = false;
  window.addEventListener('scroll', () => {
    if (ticking) return;
    ticking = true;
    requestAnimationFrame(() => { ticking = false; spy(); });
  });

  document.addEventListener('click', (e) => {
    const a = e.target.closest('a[href]');
    if (!a) return;
    e.preventDefault();
    const href = a.getAttribute('href');
    if (href.startsWith('#')) {
      document.getElementById(decodeURIComponent(href.slice(1)))?.scrollIntoView({ behavior: 'smooth' });
    } else {
      post({ type: 'open', url: a.href });
    }
  });

  return {
    render,
    // "dracula" switches the palette (style.css); light and dark follow the window's appearance.
    setTheme: (name) => { document.documentElement.dataset.theme = name; },
    find,
    findStep,
    endFind: clearFind,
    scrollToHeading: (i) => {
      if (!headings[i]) return;
      pinnedUntil = Date.now() + 800;
      setActive(i);
      headings[i].scrollIntoView({ behavior: 'smooth', block: 'start' });
    },
  };
})();
