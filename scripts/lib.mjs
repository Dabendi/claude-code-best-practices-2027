import { readFileSync } from 'node:fs';
import { marked } from 'marked';

export const REPO = 'https://github.com/Dabendi/claude-code-best-practices-2027';
export const LANGS = ['en', 'zh'];
export const PAGES = ['guide', 'cases', 'sources'];

export const read = (path) => readFileSync(path, 'utf8');

// Same rules as GitHub's heading anchors, for the characters used here.
export function slugger() {
  const seen = new Map();
  return (text) => {
    const base = text.trim().toLowerCase().replace(/[^\p{L}\p{N}\p{M}_\- ]/gu, '').replace(/ /g, '-');
    const n = seen.get(base) ?? 0;
    seen.set(base, n + 1);
    return n ? `${base}-${n}` : base;
  };
}

export const plain = (tokens) =>
  (tokens ?? []).map((t) => (t.tokens ? plain(t.tokens) : t.type === 'escape' ? t.text : (t.text ?? ''))).join('');

export function inspect(markdown) {
  const headings = [], links = [], code = [];
  let items = 0, rows = 0;
  const slug = slugger();
  marked.walkTokens(marked.lexer(markdown), (t) => {
    if (t.type === 'heading') headings.push({ depth: t.depth, text: plain(t.tokens), id: slug(plain(t.tokens)) });
    if (t.type === 'link' || t.type === 'image') links.push(t.href);
    if (t.type === 'list_item') items++;
    if (t.type === 'table') rows += t.rows.length;
    if (t.type === 'code') code.push({ lang: t.lang ?? '', text: t.text });
  });
  // Percentages and numbers with thousands separators read the same in both languages.
  const numbers = markdown.match(/\d+(\.\d+)?%|\d{1,3}(,\d{3})+/g) ?? [];
  return { headings, links, code, items, rows, numbers };
}
