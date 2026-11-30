// build.mjs: builds the help from help/src/*.md.
//
// SOURCE OF TRUTH for how the help is built. Spec: docs/help-spec.md (H1 to H7); tests: HelpDocsTests.swift
// (the source rules) and the `help-build` CI job (this script).
//
// One set of pages feeds two outputs, so the app and the website can never disagree:
//   build/help/web/                       the website (published to gh-pages /help/ by .github/workflows/help.yml)
//   build/help/DeFeedbackHost.help/       the Apple Help Book (--book; copied into the app by scripts/build-help.sh)
//
// Usage: node build.mjs [--book] [--out <dir>]
//   Without --book only the website is built (that runs anywhere). With --book the Help Book is built too,
//   and indexed with `hiutil` (macOS only).
//
// A page is help/src/<name>.md: front matter (`title`, `order`, `summary`), then Markdown. Its anchor is its file name
// (`shutdown.md` is anchor `shutdown`), which is also what the app opens (see DeFeedbackHost/Help).
// Links to other pages are written `other.md` or `other.md#heading`; images are `images/<file>` and are
// taken from docs/images. The build FAILS on a page without front matter, a link to a page that doesn't
// exist, or an image that doesn't exist.
import { execFileSync } from 'node:child_process'
import { cpSync, existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import MarkdownIt from 'markdown-it'
import anchor from 'markdown-it-anchor'

const here = dirname(fileURLToPath(import.meta.url))
const repo = resolve(here, '..')
const args = process.argv.slice(2)
const buildBook = args.includes('--book')
const outIndex = args.indexOf('--out')
const out = resolve(outIndex >= 0 ? args[outIndex + 1] : join(repo, 'build/help'))

export const BOOK_ID = 'com.eklynx.sound.DeFeedbackHost.help'
export const BOOK_FOLDER = 'DeFeedbackHost.help'
const BOOK_TITLE = 'DeFeedback Host Help'

const problems = []
const fail = (message) => problems.push(message)

// --- Reading the pages -------------------------------------------------------------------------

function parsePage(file) {
    const text = readFileSync(join(here, 'src', file), 'utf8')
    const match = text.match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/)
    if (!match) {
        fail(`${file}: no front matter (--- title, order, summary ---)`)
        return null
    }
    const meta = {}
    for (const line of match[1].split('\n')) {
        const kv = line.match(/^(\w+):\s*(.*)$/)
        if (kv) meta[kv[1]] = kv[2].trim().replace(/^"(.*)"$/, '$1')
    }
    for (const key of ['title', 'order', 'summary']) {
        if (!meta[key]) fail(`${file}: front matter is missing '${key}'`)
    }
    const slug = file.replace(/\.md$/, '')
    return { file, slug, meta: { ...meta, anchor: slug }, body: match[2] }
}

const pages = readdirSync(join(here, 'src')).filter((f) => f.endsWith('.md')).sort().map(parsePage).filter(Boolean)
pages.sort((a, b) => Number(a.meta.order) - Number(b.meta.order))
const slugs = new Set(pages.map((p) => p.slug))
const usedImages = new Set()

// --- Rendering ---------------------------------------------------------------------------------

const md = new MarkdownIt({ html: false, linkify: true, typographer: true })
    .use(anchor, { permalink: false })

// Rewrite page links (`page.md#x` becomes `page.html#x`) and check them; check images.
const defaultLinkOpen = md.renderer.rules.link_open || ((tokens, i, options, env, self) => self.renderToken(tokens, i, options))
md.renderer.rules.link_open = (tokens, i, options, env, self) => {
    const href = tokens[i].attrGet('href') || ''
    if (!/^([a-z][a-z0-9+.-]*:|#)/i.test(href)) {
        const [target, fragment] = href.split('#')
        const slug = target.replace(/\.md$/, '')
        if (!target.endsWith('.md') || !slugs.has(slug)) {
            fail(`${env.file}: link to '${href}' is not a page in help/src`)
        } else {
            tokens[i].attrSet('href', `${slug}.html${fragment ? `#${fragment}` : ''}`)
        }
    }
    return defaultLinkOpen(tokens, i, options, env, self)
}
const defaultImage = md.renderer.rules.image
md.renderer.rules.image = (tokens, i, options, env, self) => {
    const src = tokens[i].attrGet('src') || ''
    const name = src.replace(/^images\//, '')
    if (!src.startsWith('images/') || !existsSync(join(repo, 'docs/images', name))) {
        fail(`${env.file}: image '${src}' is not in docs/images`)
    } else {
        usedImages.add(name)
        tokens[i].attrSet('src', `${env.assets}images/${name}`)
        tokens[i].attrSet('loading', 'lazy')
    }
    return defaultImage(tokens, i, options, env, self)
}

const escape = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/"/g, '&quot;')

function nav(current, assets, extension) {
    const items = pages.map((p) => {
        const here = p.slug === current ? ' aria-current="page"' : ''
        return `<li><a href="${p.slug}.html"${here}>${escape(p.meta.title)}</a></li>`
    })
    return `<nav aria-label="Help topics"><ul>${items.join('')}</ul>${extension}</nav>`
}

function render(page, { book }) {
    const assets = book ? '../Shared/' : ''
    const body = md.render(page.body, { file: page.file, assets })
    const index = pages.indexOf(page)
    const prev = pages[index - 1]
    const next = pages[index + 1]
    const pager = `<footer class="pager">${prev ? `<a href="${prev.slug}.html">‹ ${escape(prev.meta.title)}</a>` : '<span></span>'}${next ? `<a href="${next.slug}.html">${escape(next.meta.title)} ›</a>` : '<span></span>'}</footer>`
    const web = book ? '' : '<p class="site">DeFeedback Host Help · <a href="https://github.com/eklynx/LynxDeFeedbackHost">Project on GitHub</a></p>'
    return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${escape(page.meta.title)} · ${BOOK_TITLE}</title>
<meta name="AppleTitle" content="${escape(page.meta.title)}">
<meta name="description" content="${escape(page.meta.summary)}">
<meta name="robots" content="anchors">
<link rel="stylesheet" href="${assets}style.css">
</head>
<body>
<a name="${page.meta.anchor}"></a>
${nav(page.slug, assets, '')}
<main>
<h1>${escape(page.meta.title)}</h1>
${body}
${pager}
${web}
</main>
</body>
</html>
`
}

// --- Writing the outputs -----------------------------------------------------------------------

function copyAssets(dir) {
    mkdirSync(join(dir, 'images'), { recursive: true })
    cpSync(join(here, 'assets/style.css'), join(dir, 'style.css'))
    for (const name of usedImages) cpSync(join(repo, 'docs/images', name), join(dir, 'images', name))
}

function bookInfoPlist() {
    return `<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>en</string>
	<key>CFBundleIdentifier</key>
	<string>${BOOK_ID}</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>${BOOK_TITLE}</string>
	<key>CFBundlePackageType</key>
	<string>BNDL</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0</string>
	<key>CFBundleSignature</key>
	<string>hbwr</string>
	<key>CFBundleVersion</key>
	<string>1</string>
	<key>HPDBookAccessPath</key>
	<string>index.html</string>
	<key>HPDBookIndexPath</key>
	<string>search.helpindex</string>
	<key>HPDBookTitle</key>
	<string>${BOOK_TITLE}</string>
	<key>HPDBookType</key>
	<string>3</string>
</dict>
</plist>
`
}

if (!pages.some((p) => p.slug === 'index')) fail('help/src/index.md (the contents page) is missing')

const web = join(out, 'web')
const book = join(out, BOOK_FOLDER)
const webPages = pages.map((page) => [page, render(page, { book: false })])
const bookPages = buildBook ? pages.map((page) => [page, render(page, { book: true })]) : []

if (problems.length > 0) {
    console.error(`help build failed:\n${problems.map((p) => `  - ${p}`).join('\n')}`)
    process.exit(1)
}

rmSync(web, { recursive: true, force: true })
mkdirSync(web, { recursive: true })
for (const [page, html] of webPages) writeFileSync(join(web, `${page.slug}.html`), html)
copyAssets(web)
writeFileSync(join(web, '.nojekyll'), '')
console.log(`web: ${pages.length} pages in ${web}`)

if (buildBook) {
    rmSync(book, { recursive: true, force: true })
    const lproj = join(book, 'Contents/Resources/en.lproj')
    mkdirSync(lproj, { recursive: true })
    writeFileSync(join(book, 'Contents/Info.plist'), bookInfoPlist())
    for (const [page, html] of bookPages) writeFileSync(join(lproj, `${page.slug}.html`), html)
    copyAssets(join(book, 'Contents/Resources/Shared'))
    if (process.platform === 'darwin') {
        execFileSync('hiutil', ['-Caf', join(lproj, 'search.helpindex'), lproj], { stdio: 'inherit' })
    } else {
        console.warn('hiutil is macOS only: the Help Book has no search index')
    }
    console.log(`book: ${pages.length} pages in ${book}`)
}
