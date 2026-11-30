# Help: spec

Source of truth in code: `help/build.mjs` (the build), `help/src/*.md` (the pages), `DeFeedbackHost/Help/HelpOpening.swift`
(contract), `BundleHelpOpener.swift`, `HelpCommands.swift`. Origin: GitHub issue #4. Tests:
`DeFeedbackHostTests/HelpDocsTests.swift`; the build itself is checked by the `help-build` CI job.

## Model

The end-user help is written once, as Markdown pages in `help/src/`, and built twice by `help/build.mjs`:

- an Apple **Help Book** (`DeFeedbackHost.help`) that an archive copies into the app's Resources
  (`scripts/build-help.sh`, the "Build Help Book" phase), opened from Help › DeFeedback Host Help, and
- a **website** published to `https://eklynx.github.io/LynxDeFeedbackHost/help/` (gh-pages `/help/`,
  `.github/workflows/help.yml`), reachable from Help › Online Help.

A page's **anchor** is its file name without `.md` (`first-run`); `index` is the contents page. The website URL of a
page is `<base>/<anchor>.html`. Pages are English only. Screenshots are not part of this version.

## Rules

| Id | Rule | Test |
|----|------|------|
| H1 | Every page has front matter with `title`, `order` and `summary`, and there is an `index.md` contents page. | `pagesHaveFrontMatter` |
| H2 | Every link to another page resolves to a page in `help/src`, and every image is in `docs/images`. The build fails otherwise. | `linksAndImagesResolve` |
| H3 | Every control label and warning the help explains exists in the app's source (so a rename can't leave the help stale) and appears in the help. | `controlLabelsAreExplained`, `warningsAreExplained` |
| H4 | The app declares the Help Book (`CFBundleHelpBookFolder`, `CFBundleHelpBookName`, matching `HelpLocations` and the build); an archive builds it before the DMG is made, CI checks it is in the app, and a release is refused without it (with its search index). | `appDeclaresTheHelpBook`, `archiveBuildsTheHelpBook` |
| H5 | The Help menu opens the Help Book at a page when this build has one, else the same page on the website; Online Help always opens the website. Nothing throws. | `opensTheBook`, `fallsBackToTheWebsite`, `onlineHelpAlwaysOpensTheWebsite` |
| H6 | The website publish runs on pushes to `main` that change the help, in its own concurrency group, and replaces only `help/` (and the branch README), so it can't alter `appcast.xml`. | `publishTouchesOnlyHelp` |
| H7 | CI builds the help on every pull request (`help-build`, required through `ci-ok`) and Dependabot watches `help/`'s npm dependencies. | `ciBuildsTheHelp` |

## Writing the pages

- Write for someone who uses the app, not someone who builds it. Say what a control does and what to watch out for.
- Use the control's exact label, in bold, so the help can be found by what the user sees (H3).
- Keep one topic per page, with the caveats beside the thing they apply to.
- A new setting or warning in the app means a help change in the same PR; add its label to the list in
  `HelpDocsTests`.

## Manual checklist (needs a build installed on a Mac)

1. Help › **DeFeedback Host Help** opens Help Viewer on the contents page; the links and images work.
2. Type a term (for example "sample rate") into the Help menu's search field: matching pages are listed and open.
3. Help › **Online Help** opens the website; **Report a Problem…** opens the issue tracker.
4. After a push to `main` that changes `help/`, the Help workflow is green and `/help/` shows the change; the next
   nightly still publishes `appcast.xml`.
