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
    scrollToHeading: (i) => {
      if (!headings[i]) return;
      pinnedUntil = Date.now() + 800;
      setActive(i);
      headings[i].scrollIntoView({ behavior: 'smooth', block: 'start' });
    },
  };
})();
