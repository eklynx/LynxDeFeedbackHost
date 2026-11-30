//
//  HelpOpening.swift
//  DeFeedbackHost
//
//  ┌─────────────────────────────────────────────────────────────────────────────────────────┐
//  │ AI AGENTS: this file is the SOURCE OF TRUTH for the `Help` namespace. Read the contract │
//  │ below before opening help from anywhere. Implementation: BundleHelpOpener.swift; menu:  │
//  │ HelpCommands.swift; spec: docs/help-spec.md (GitHub #4); tests: HelpDocsTests.swift.    │
//  └─────────────────────────────────────────────────────────────────────────────────────────┘
//
//  # Model
//
//  The help pages are written once (help/src/*.md) and built twice: into an Apple Help Book that is
//  copied into the app (`DeFeedbackHost.help`, in Contents/Resources) and into a website
//  (`HelpLocations.onlineBase`). A page's anchor is its file name without ".md" (`shutdown`,
//  `first-run`, ...); `index` is the contents page.
//
//  # `HelpOpening` contract
//
//  - `openHelp(anchor:)`, happy path: opens the page `anchor` in the built-in Help Book (Help Viewer).
//  - Edge cases: when this build has no Help Book (Debug builds, which skip the Help Book step), it opens the same
//    page on the website instead. An unknown anchor opens the book's contents page (Help Viewer decides). It never
//    throws and never blocks; if even opening the website fails there is nothing to do and nothing is reported.
//  - `openOnlineHelp(anchor:)`: always opens the website page, for people who prefer a browser.
//  - Threading: call from the main actor.
//
import Foundation

@MainActor
protocol HelpOpening: AnyObject {
    /// Opens a page of the built-in help. See the contract above.
    func openHelp(anchor: String)
    /// Opens a page of the online help in the default browser.
    func openOnlineHelp(anchor: String)
}

/// Where the help and the places it points to live.
enum HelpLocations {
    /// The website copy of the help (published to gh-pages `/help/` by .github/workflows/help.yml).
    static let onlineBase = URL(string: "https://eklynx.github.io/LynxDeFeedbackHost/help/")!
    /// Where problems are reported.
    static let issues = URL(string: "https://github.com/eklynx/LynxDeFeedbackHost/issues")!
    /// The Help Book's folder name inside the app's Resources. Must match `CFBundleHelpBookFolder` (SparkleInfo.plist).
    static let bookFolder = "DeFeedbackHost.help"
    /// The Help Book's bundle identifier. Must match `CFBundleHelpBookName` (SparkleInfo.plist).
    static let bookName = "com.eklynx.sound.DeFeedbackHost.help"
    /// The contents page.
    static let contentsAnchor = "index"

    /// The website URL of a help page.
    static func onlineURL(anchor: String) -> URL {
        onlineBase.appending(path: "\(anchor).html")
    }
}
