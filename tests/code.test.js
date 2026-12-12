// Checks for Resources/web/code.js (the YAML / dotenv / Dockerfile code view).
// Run: node tests/code.test.js
const assert = require('node:assert/strict');
require('../Resources/web/code.js');
const { kind, html } = globalThis.MDMAcCode;

// The file name picks the view; Markdown and unknown files get none.
const kinds = {
  'compose.yaml': 'yaml', 'ci.yml': 'yaml', 'config.yml.example': 'yaml',
  '.env': 'dotenv', '.env.example': 'dotenv', '.env.production.local': 'dotenv', 'prod.env': 'dotenv',
  'Dockerfile': 'dockerfile', 'Dockerfile.dev': 'dockerfile', 'api.dockerfile': 'dockerfile', 'Containerfile': 'dockerfile',
  '.gitignore': 'ignore', '.dockerignore': 'ignore', '.npmignore': 'ignore', '.gitignore.example': 'ignore',
  'README.md': null, 'gitignore': null, '.gitattributes': null, 'Dockerfile.md': null, 'Makefile': null, '.envrc': null, 'env': null, 'notes.txt': null,
};
for (const [name, expected] of Object.entries(kinds)) assert.equal(kind(name), expected, name);

const unescape = (s) => s.replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&amp;/g, '&');
const text = (h) => unescape(h.replace(/<[^>]+>/g, ''));
const tokens = (h, cls) => [...h.matchAll(new RegExp(`<span class="t-${cls}">([^<]*)</span>`, 'g'))].map((m) => unescape(m[1]).trim());
const outline = (h) => [...h.matchAll(/data-level="(\d)" data-outline="([^"]*)"/g)].map((m) => `${m[1]}:${unescape(m[2])}`);

// YAML: a # or a colon inside quotes or inside a block scalar is text, not a comment or a key.
const yaml = `name: demo  # the name
services:
  web:
    image: "nginx:1.27 # not a comment"
    command: |
      echo "a: b"  # still text
    replicas: 3
  db: {}
<b>&: true
`;
const y = html(yaml, 'yaml');
assert.equal(text(y), yaml.trimEnd(), 'yaml text is unchanged');
assert.deepEqual(tokens(y, 'com'), ['# the name']);
assert.deepEqual(tokens(y, 'key'), ['name', 'services', 'web', 'image', 'command', 'replicas', 'db', '<b>&']);
assert.deepEqual(tokens(y, 'num'), ['3']);
assert.deepEqual(outline(y), ['1:name', '1:services', '2:web', '2:db', '1:<b>&']);
assert.ok(!y.includes('<b>'), 'markup in the file stays text');

// dotenv: quoted values keep their #, export is a keyword, variables are marked inside values.
const env = `# secrets
export API_KEY="a # b"   # trailing
URL=https://\${HOST}:$PORT/x
EMPTY=
`;
const e = html(env, 'dotenv');
assert.equal(text(e), env.trimEnd(), 'dotenv text is unchanged');
assert.deepEqual(tokens(e, 'com'), ['# secrets', '# trailing']);
assert.deepEqual(tokens(e, 'key'), ['API_KEY', 'URL', 'EMPTY']);
assert.deepEqual(tokens(e, 'var'), ['${HOST}', '$PORT']);
assert.deepEqual(outline(e), ['1:API_KEY', '1:URL', '1:EMPTY']);

// Dockerfile: a # is a comment only at line start; a continued line doesn't start an instruction.
const docker = `# syntax=docker/dockerfile:1
FROM --platform=$BUILDPLATFORM node:22 AS build
RUN npm ci && \\
    run build  # not a comment
FROM alpine
CMD ["sh"]
`;
const d = html(docker, 'dockerfile');
assert.equal(text(d), docker.trimEnd(), 'dockerfile text is unchanged');
assert.deepEqual(tokens(d, 'com'), ['# syntax=docker/dockerfile:1']);
assert.deepEqual(tokens(d, 'kw'), ['FROM', 'AS', 'RUN', 'FROM', 'CMD']);
assert.deepEqual(outline(d), ['1:build (node:22)', '1:alpine']);

// Ignore files: comments, the ! of a re-included path, wildcards; comments that open a block are sections.
const ignore = `# Dependencies
node_modules/
# not a section

## Logs ##
*.log
!keep.log
build/**/[Tt]mp?
`;
const g = html(ignore, 'ignore');
assert.equal(text(g), ignore.trimEnd(), 'ignore text is unchanged');
assert.deepEqual(tokens(g, 'com'), ['# Dependencies', '# not a section', '## Logs ##']);
assert.deepEqual(tokens(g, 'kw'), ['!']);
assert.deepEqual(tokens(g, 'meta'), ['*', '**', '[Tt]', '?']);
assert.deepEqual(outline(g), ['1:Dependencies', '1:Logs']);

// Windows line endings and an empty file don't break the line count.
assert.equal((html('a: 1\r\nb: 2\r\n', 'yaml').match(/class="line"/g) || []).length, 2);
assert.equal((html('', 'dotenv').match(/class="line"/g) || []).length, 1);

console.log('code.js: all checks passed');
