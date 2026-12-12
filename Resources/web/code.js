// Which view a file gets, by its name, and the code view for the files that are not Markdown:
// YAML, TOML, dotenv, Dockerfile and ignore files (.gitignore, .dockerignore…).
// Pure string functions (no DOM), shared by the app window and the Quick Look extension.
// No regex lookbehind: Safari/JavaScriptCore on macOS 13.0–13.2 can't parse it.
globalThis.MDMAcCode = (() => {
  const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const span = (cls, s) => (s ? `<span class="t-${cls}">${esc(s)}</span>` : '');

  const MARKDOWN = /\.(md|markdown|mdown|mdwn|mkd|mkdn|mkdown|markdn|mdtxt|mdtext|rmd|qmd|livemd|mdx|mdc)$/;
  const RULES = /^\.(cursor|windsurf|cline)rules$/;  // instructions for AI assistants, written in Markdown
  // Project documents without an extension: plain text more often than Markdown, so line breaks are kept.
  const DOCS = /^(changelog|changes|history|contributing|contributors|authors|maintainers|todo|notice)$/;
  const TEMPLATE = /\.(example|sample|dist|template|tmpl|default)$/;

  // The view a file name gets: 'markdown', a code view, or null for a name MDMAc doesn't know.
  function kind(name) {
    let n = name.toLowerCase();
    if (MARKDOWN.test(n) || RULES.test(n) || DOCS.test(n)) return 'markdown';
    n = n.replace(TEMPLATE, '');                      // compose.yml.example, .env.sample…
    if (/\.ya?ml$/.test(n)) return 'yaml';
    if (/\.toml$/.test(n) || /^(uv|cargo|poetry|pdm)\.lock$/.test(n) || n === 'pipfile') return 'toml';
    if (/^\.env(\.[\w.-]+)?$/.test(n) || /.\.env$/.test(n)) return 'dotenv';
    if (/^(dockerfile|containerfile)(\.[\w.-]+)?$/.test(n) || /.\.dockerfile$/.test(n)) return 'dockerfile';
    if (/^\.[\w-]*ignore$/.test(n)) return 'ignore';  // .gitignore, .dockerignore, .npmignore…
    return null;
  }

  // What to give the Markdown parser for a file: the text without its YAML front matter and, for
  // MDX, without its import/export blocks; `breaks` keeps the line breaks of plain-text documents.
  function markdown(text, name) {
    const n = name.toLowerCase();
    const source = text.replace(/^---\r?\n[\s\S]*?\r?\n---\r?\n/, '');
    return { source: /\.mdx$/.test(n) ? withoutEsm(source) : source, breaks: DOCS.test(n) };
  }

  // MDX: a line that starts with import or export opens a block of JavaScript that runs to the
  // next blank line. Fenced code is left alone.
  function withoutEsm(text) {
    let fence = null, skipping = false;
    return text.split('\n').filter((line) => {
      if (skipping) {
        if (line.trim()) return false;
        skipping = false;
      }
      const mark = line.match(/^\s*(`{3,}|~{3,})/);
      if (mark) fence = !fence ? mark[1][0] : mark[1][0] === fence ? null : fence;
      else if (!fence && /^(import|export)\s/.test(line)) skipping = true;
      return !skipping;
    }).join('\n');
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
      } else if ((c === '"' || c === "'") && (!prev || '[{,:='.includes(prev))) {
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

  // --- TOML -----------------------------------------------------------------

  const TOML_NAME = `(?:[\\w-]+|"[^"]*"|'[^']*')(?:\\s*\\.\\s*(?:[\\w-]+|"[^"]*"|'[^']*'))*`; // a.b."c d"
  const TOML_KEY = new RegExp(`^(\\s*)(${TOML_NAME})(\\s*=)(.*)$`);
  const TOML_TABLE = new RegExp(`^(\\s*\\[\\[?\\s*)(${TOML_NAME})(\\s*\\]\\]?)(\\s*(?:#.*)?)$`);
  // strings (also """…""" on one line, or the """ that opens or closes a longer one), booleans, numbers and dates
  const TOML_VALUE = /("""[\s\S]*?"""|'''[\s\S]*?'''|"""|'''|"(?:[^"\\]|\\.)*"|'[^']*')|(\b(?:true|false|inf|nan)\b)|(\b\d[\w.:+-]*)/g;
  const opens = (text, quotes) => (text.split(quotes).length - 1) % 2 === 1;

  function toml(lines) {
    let multi = null;   // the """ or ''' of a string that continues on the next lines
    let inTable = false;
    const value = (v) => {
      const [val, com] = splitComment(v);
      multi = opens(val, '"""') ? '"""' : opens(val, "'''") ? "'''" : null;
      return paint(val, TOML_VALUE, ['str', 'lit', 'num']) + span('com', com);
    };
    return lines.map((line, i) => {
      if (multi) {
        if (line.includes(multi)) multi = null;
        return { h: span('str', line) };
      }
      if (/^\s*#/.test(line)) return { h: span('com', line) };

      const table = line.match(TOML_TABLE);
      if (table) {
        inTable = true;
        // [[package]] repeats in lock files: list it with the name on the next line, "package anyio"
        const named = table[1].includes('[[') && (lines[i + 1] || '').match(/^\s*name\s*=\s*"([^"]*)"/);
        return {
          h: span('meta', table[1] + table[2] + table[3]) + span('com', table[4]),
          o: [1, named ? `${table[2]} ${named[1]}` : table[2]],
        };
      }
      const key = line.match(TOML_KEY);
      if (!key) return { h: value(line) }; // inside an array that spans lines
      return {
        h: esc(key[1]) + span('key', key[2]) + esc(key[3]) + value(key[4]),
        o: inTable ? null : [1, key[2]],  // keys above the first table are listed too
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
  // TOML tables, variables, build stages, sections of an ignore file) carry data-outline and data-level.
  function html(text, kind) {
    const lines = text.replace(/\r\n?/g, '\n').replace(/\n$/, '').split('\n');
    const rows = { yaml, toml, dotenv, dockerfile, ignore }[kind](lines);
    return `<pre class="code" style="--digits:${String(lines.length).length}">` + rows.map((r) =>
      `<span class="line"${r.o ? ` data-level="${r.o[0]}" data-outline="${esc(r.o[1])}"` : ''}>${r.h}</span>`
    ).join('\n') + '</pre>';
  }

  return { kind, markdown, html };
})();
