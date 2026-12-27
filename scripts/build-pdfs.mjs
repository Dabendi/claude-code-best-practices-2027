// Render each language's guide, cases and sources into one PDF with headless Chrome.
// Override the browser with CHROME=/path/to/browser.
import { execFile } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, posix, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { promisify } from 'node:util';
import { Marked } from 'marked';
import { LANGS, PAGES, REPO, plain, read, slugger } from './lib.mjs';

process.chdir(resolve(dirname(fileURLToPath(import.meta.url)), '..'));

const chrome = [
  process.env.CHROME,
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge',
  '/usr/bin/google-chrome',
  '/usr/bin/chromium',
].find((p) => p && existsSync(p));
if (!chrome) throw new Error('Chrome, Chromium or Edge not found. Set CHROME=/path/to/browser.');

const cover = {
  en: { lang: 'en', eyebrow: 'Unofficial guide · 2027 edition', title: 'Claude Code Best Practices', sub: 'What to configure, what to leave alone, and what real teams learned.', note: 'Written with AI from public sources, each one linked. Not affiliated with Anthropic. Behavior changes often, so check the official docs before you rely on a detail.', date: 'Sources read 27 December 2026', contents: 'Contents' },
  zh: { lang: 'zh-CN', eyebrow: '非官方指南 · 2027 版', title: 'Claude Code 最佳实践', sub: '该配置什么，哪些不用管，以及真实团队学到了什么。', note: '本文由 AI 根据公开资料撰写，每条资料都附有链接，与 Anthropic 无关。产品行为经常变化，依赖某个细节之前请先查官方文档。', date: '资料读取于 2026 年 12 月 27 日', contents: '目录' },
};

function render(lang) {
  const toc = [];
  const body = PAGES.map((page) => {
    const slug = slugger();
    const link = (href) => {
      if (/^[a-z]+:/.test(href)) return href;
      const [path, hash = ''] = href.split('#');
      if (!path) return `#${page}--${decodeURIComponent(hash)}`;
      const target = posix.normalize(posix.join('docs', lang, path));
      const other = PAGES.find((p) => target === `docs/${lang}/${p}.md`);
      return other ? `#${other}${hash ? `--${decodeURIComponent(hash)}` : ''}` : `${REPO}/blob/main/${target}`;
    };
    const md = new Marked({
      renderer: {
        heading({ tokens, depth }) {
          const text = plain(tokens);
          const id = `${page}--${slug(text)}`;
          if (depth <= 2) toc.push({ depth, text, id });
          return `<h${depth} id="${id}">${this.parser.parseInline(tokens)}</h${depth}>\n`;
        },
      },
      walkTokens(t) { if (t.type === 'link') t.href = link(t.href); },
    });
    return `<section id="${page}">${md.parse(read(`docs/${lang}/${page}.md`))}</section>`;
  }).join('\n');
  const c = cover[lang];
  const items = toc.map((t) => `<li class="d${t.depth}"><a href="#${t.id}">${t.text.replace(/&/g, '&amp;').replace(/</g, '&lt;')}</a></li>`).join('');
  return `<!doctype html><html lang="${c.lang}"><meta charset="utf-8"><title>${c.title} 2027</title><style>${read('scripts/print.css')}</style>
<div class="cover"><p class="eyebrow">${c.eyebrow}</p><h1>${c.title} <b>2027</b></h1><p class="sub">${c.sub}</p><div class="foot"><p>${c.note}</p><p>${c.date}</p></div></div>
<nav><h2>${c.contents}</h2><ol>${items}</ol></nav>${body}</html>`;
}

mkdirSync('build', { recursive: true });
await Promise.all(LANGS.map(async (lang) => {
  const html = resolve(`build/${lang}.html`);
  const pdf = resolve(`Claude-Code-Best-Practices-2027-${lang}.pdf`);
  writeFileSync(html, render(lang));
  const profile = mkdtempSync(join(tmpdir(), 'ccbp-'));
  try {
    await promisify(execFile)(chrome, ['--headless=new', '--disable-gpu', '--no-first-run', `--user-data-dir=${profile}`,
      '--no-pdf-header-footer', `--print-to-pdf=${pdf}`, pathToFileURL(html).href], { timeout: 60000 });
  } finally {
    rmSync(profile, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 });
  }
  console.log(`built ${pdf}`);
}));
