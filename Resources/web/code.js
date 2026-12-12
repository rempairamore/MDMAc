// Code view for the files MDMAc shows that are not Markdown: YAML, dotenv, Dockerfile and
// ignore files (.gitignore, .dockerignore…).
// Pure string functions (no DOM), shared by the app window and the Quick Look extension.
// No regex lookbehind: Safari/JavaScriptCore on macOS 13.0–13.2 can't parse it.
globalThis.MDMAcCode = (() => {
  const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const span = (cls, s) => (s ? `<span class="t-${cls}">${esc(s)}</span>` : '');

  const MARKDOWN = /\.(md|markdown|mdown|mdwn|mkd|mkdn|mkdown|markdn|mdtxt|mdtext|rmd|qmd|livemd)$/;
  const TEMPLATE = /\.(example|sample|dist|template|tmpl|default)$/;

  // The code view a file name gets, or null (Markdown, or a file MDMAc doesn't show).
  function kind(name) {
    let n = name.toLowerCase();
    if (MARKDOWN.test(n)) return null;
    n = n.replace(TEMPLATE, '');                      // compose.yml.example, .env.sample…
    if (/\.ya?ml$/.test(n)) return 'yaml';
    if (/^\.env(\.[\w.-]+)?$/.test(n) || /.\.env$/.test(n)) return 'dotenv';
    if (/^(dockerfile|containerfile)(\.[\w.-]+)?$/.test(n) || /.\.dockerfile$/.test(n)) return 'dockerfile';
    if (/^\.[\w-]*ignore$/.test(n)) return 'ignore';  // .gitignore, .dockerignore, .npmignore…
    return null;
  }

  // Repaints the matches of `re`: the capturing group that matched picks the class.
  function paint(text, re, classes) {
    let out = '', last = 0;
    for (const m of text.matchAll(re)) {
      if (!m[0]) continue;
      out += esc(text.slice(last, m.index)) + span(classes[m.findIndex((g, i) => i > 0 && g !== undefined) - 1], m[0]);
      last = m.index + m[0].length;
    }
    return out + esc(text.slice(last));
  }

  // Splits "value # comment" at a # outside quotes. A quote only opens at the start of a value.
  function splitComment(v) {
    let quote = null, prev = '';
    for (let i = 0; i < v.length; i++) {
      const c = v[i];
      if (quote) {
        if (c === '\\' && quote === '"') i++;
        else if (c === quote) quote = null;
      } else if ((c === '"' || c === "'") && (!prev || '[{,:'.includes(prev))) {
        quote = c;
      } else if (c === '#' && (i === 0 || /\s/.test(v[i - 1]))) {
        return [v.slice(0, i), v.slice(i)];
      }
      if (!/\s/.test(c)) prev = c;
    }
    return [v, ''];
  }

  const VARS = /(\$\{[^}]*\}|\$[A-Za-z_]\w*)/g;

  // --- YAML -----------------------------------------------------------------

  function yamlScalar(v) {
    const t = v.trim();
    if (!t) return esc(v);
    const cls = /^(true|false|null|yes|no|on|off|~)$/i.test(t) ? 'lit'
      : /^[-+]?(\d[\d_]*(\.\d+)?(e[-+]?\d+)?|0x[\da-f]+|0o[0-7]+|\.inf|\.nan)$/i.test(t) ? 'num'
      : /^([|>][-+\d]*|[&*!]\S+)$/.test(t) ? 'meta'
      : 'str';
    return span(cls, v);
  }

  const YAML_KEY = /^(\s*(?:-\s+)*)("[^"]*"|'[^']*'|[^\s#"'\[{][^#]*?)(\s*:)(?=\s|$)(.*)$/;
  const BLOCK = /(^|\s)[|>][-+\d]*\s*$/; // "key: |" or "- >-": the lines below are literal text

  function yaml(lines) {
    let block = -1; // column of the entry that opened a block scalar, or -1
    let sub = -1;   // indent of the keys right under the current top-level key (-2: it has none)
    return lines.map((line) => {
      const indent = line.search(/\S/);
      if (block >= 0) {
        if (indent < 0 || indent > block) return { h: span('str', line) };
        block = -1;
      }
      if (indent < 0) return { h: '' };
      if (line[indent] === '#') return { h: span('com', line) };
      if (/^(---|\.\.\.)(\s|$)/.test(line)) return { h: span('meta', line) };

      const m = line.match(YAML_KEY);
      const plainKey = m && !m[1].includes('-');
      if (indent === 0) sub = -1;
      else if (sub === -1) sub = plainKey ? indent : -2;

      if (!m) {
        const [, pre, rest] = line.match(/^(\s*(?:-(?:\s+|$))*)(.*)$/);
        const [val, com] = splitComment(rest);
        if (BLOCK.test(val)) block = indent;
        return { h: esc(pre) + yamlScalar(val) + span('com', com) };
      }
      const [, pre, key, colon, rest] = m;
      const [val, com] = splitComment(rest);
      if (BLOCK.test(val)) block = pre.length;
      const level = !plainKey ? 0 : indent === 0 ? 1 : indent === sub ? 2 : 0;
      return {
        h: esc(pre) + span('key', key) + esc(colon) + yamlScalar(val) + span('com', com),
        o: level ? [level, key.replace(/^(["'])(.*)\1$/, '$2')] : null,
      };
    });
  }

  // --- dotenv ---------------------------------------------------------------

  function dotenv(lines) {
    return lines.map((line) => {
      if (/^\s*#/.test(line)) return { h: span('com', line) };
      const m = line.match(/^(\s*)(export\s+)?([A-Za-z_][\w.-]*)(\s*=\s*)(.*)$/);
      if (!m) return { h: esc(line) };
      const [val, com] = splitComment(m[5]);
      return {
        h: esc(m[1]) + span('kw', m[2]) + span('key', m[3]) + esc(m[4])
          + (val ? `<span class="t-str">${paint(val, VARS, ['var'])}</span>` : '') + span('com', com),
        o: [1, m[3]],
      };
    });
  }

  // --- Dockerfile -----------------------------------------------------------

  const INSTRUCTION = /^(\s*)(FROM|RUN|CMD|LABEL|MAINTAINER|EXPOSE|ENV|ADD|COPY|ENTRYPOINT|VOLUME|USER|WORKDIR|ARG|ONBUILD|STOPSIGNAL|HEALTHCHECK|SHELL)(?=\s|$)(.*)$/i;
  // strings, variables and --flags; a # is only a comment at the start of a line
  const DOCKER = /("(?:[^"\\]|\\.)*"|'[^']*')|(\$\{[^}]*\}|\$[A-Za-z_]\w*)|(\s--[a-z][\w-]*)/gi;
  const DOCKER_FROM = new RegExp(DOCKER.source + '|(\\sAS(?=\\s))', 'gi'); // FROM image AS stage
  const DOCKER_CLASSES = ['str', 'var', 'meta', 'kw'];

  // "FROM --platform=x node:22 AS build" is listed as "build (node:22)", "FROM alpine" as "alpine".
  function stage(rest) {
    const words = rest.trim().split(/\s+/).filter((w) => !w.startsWith('--'));
    const as = words.findIndex((w) => /^as$/i.test(w));
    return as > 0 && words[as + 1] ? `${words[as + 1]} (${words[0]})` : words[0] || 'FROM';
  }

  function dockerfile(lines) {
    let continued = false; // the previous line ended with a backslash
    return lines.map((line) => {
      if (/^\s*#/.test(line)) return { h: span('com', line) }; // comments don't end a continuation
      const m = !continued && line.match(INSTRUCTION);
      continued = /\\\s*$/.test(line);
      if (!m) return { h: paint(line, DOCKER, DOCKER_CLASSES) };
      const from = /^from$/i.test(m[2]);
      return {
        h: esc(m[1]) + span('kw', m[2]) + paint(m[3], from ? DOCKER_FROM : DOCKER, DOCKER_CLASSES),
        o: from ? [1, stage(m[3])] : null,
      };
    });
  }

  // --- ignore files -----------------------------------------------------------

  // Comments, the ! that re-includes a path, and wildcards. A comment that opens a block of
  // patterns (the first line, or the one after a blank line) names a section of the outline.
  function ignore(lines) {
    return lines.map((line, i) => {
      if (/^\s*#/.test(line)) {
        const title = line.replace(/^[\s#=*-]+|[\s#=*-]+$/g, '');
        const opensBlock = i === 0 || !lines[i - 1].trim();
        return { h: span('com', line), o: opensBlock && title ? [1, title] : null };
      }
      const [, indent, not, pattern] = line.match(/^(\s*)(!?)(.*)$/);
      return { h: esc(indent) + span('kw', not) + paint(pattern, /(\*\*?|\?|\[[^\]]*\])/g, ['meta']) };
    });
  }

  // --------------------------------------------------------------------------

  // The whole file as one numbered <pre>. Lines that belong in the outline (top-level YAML keys,
  // variables, build stages, sections of an ignore file) carry data-outline and data-level.
  function html(text, kind) {
    const lines = text.replace(/\r\n?/g, '\n').replace(/\n$/, '').split('\n');
    const rows = { yaml, dotenv, dockerfile, ignore }[kind](lines);
    return `<pre class="code" style="--digits:${String(lines.length).length}">` + rows.map((r) =>
      `<span class="line"${r.o ? ` data-level="${r.o[0]}" data-outline="${esc(r.o[1])}"` : ''}>${r.h}</span>`
    ).join('\n') + '</pre>';
  }

  return { kind, html };
})();
