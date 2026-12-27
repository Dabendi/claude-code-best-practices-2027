// Consistency checks for the docs. Add --external to also request every outside link.
import { existsSync, readdirSync } from 'node:fs';
import { dirname, join, normalize, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { LANGS, PAGES, inspect, read } from './lib.mjs';

process.chdir(resolve(dirname(fileURLToPath(import.meta.url)), '..'));
const problems = [];
const walk = (dir) => readdirSync(dir, { withFileTypes: true }).flatMap((e) =>
  ['.git', 'node_modules', 'build'].includes(e.name) ? [] : e.isDirectory() ? walk(join(dir, e.name)) : [join(dir, e.name)]);
const files = walk('.');
const pages = new Map(files.filter((f) => f.endsWith('.md')).map((f) => [normalize(f), inspect(read(f))]));
const external = new Map();

for (const [file, { links, code }] of pages) {
  for (const href of links) {
    if (/^https?:/.test(href)) { external.set(href.split('#')[0], file); continue; }
    if (/^[a-z]+:/.test(href)) continue;
    const [path, hash] = href.split('#');
    const target = path ? normalize(join(dirname(file), decodeURIComponent(path))) : file;
    if (!existsSync(target)) problems.push(`${file}: missing file ${href}`);
    else if (hash && pages.has(target) && !pages.get(target).headings.some((h) => h.id === decodeURIComponent(hash)))
      problems.push(`${file}: missing anchor ${href}`);
  }
  for (const { lang, text } of code) if (lang.startsWith('json')) {
    try { JSON.parse(text); } catch (e) { problems.push(`${file}: invalid JSON block: ${e.message}`); }
  }
}
for (const f of files.filter((f) => f.endsWith('.json'))) {
  try { JSON.parse(read(f)); } catch (e) { problems.push(`${f}: ${e.message}`); }
}

// The two languages must have the same shape, sources and commands.
const pairs = [...PAGES.map((p) => LANGS.map((l) => normalize(`docs/${l}/${p}.md`))), ['README.md', 'README.zh-CN.md'],
  ...['SKILL.md', 'references/checklist.md'].map((f) => ['skill/claude-code-best-practices-en', 'skill/claude-code-best-practices'].map((d) => normalize(`${d}/${f}`)))];
const shape = {
  'list items': (p) => p.items,
  'table rows': (p) => p.rows,
  numbers: (p) => [...p.numbers].sort().join(' '),
  headings: (p) => p.headings.map((h) => h.depth).join(),
  'outside links': (p) => p.links.filter((l) => /^https?:/.test(l)).sort().join('\n'),
  'JSON and shell blocks': (p) => p.code.filter((c) => /^(json|bash)/.test(c.lang)).map((c) => c.text.replaceAll('claude-code-best-practices-en', 'claude-code-best-practices').replace(/^\s*#.*$/gm, '')).join('\n--\n'),
};
for (const [a, b] of pairs) {
  if (!pages.has(a) || !pages.has(b)) { problems.push(`missing ${pages.has(a) ? b : a}`); continue; }
  for (const [name, get] of Object.entries(shape))
    if (get(pages.get(a)) !== get(pages.get(b))) problems.push(`${a} and ${b}: ${name} differ`);
}

if (process.argv.includes('--external')) {
  const queue = [...external.keys()];
  await Promise.all(Array.from({ length: 12 }, async () => {
    for (let url; (url = queue.pop()); ) {
      const status = await fetch(url, { signal: AbortSignal.timeout(20000), headers: { 'user-agent': 'Mozilla/5.0 link-check' } })
        .then((r) => { r.body?.cancel(); return r.status; }, (e) => e.name);
      // 403 and 429 mean the site refuses scripts, not that the page is gone.
      if ([403, 429].includes(status)) console.log(`check by hand (${status}): ${url}`);
      else if (status !== 200) problems.push(`${external.get(url)}: ${status} ${url}`);
    }
  }));
}

for (const p of problems) console.error(`FAIL  ${p}`);
console.log(`${pages.size} Markdown files, ${external.size} outside links, ${problems.length} problems`);
process.exit(problems.length ? 1 : 0);
