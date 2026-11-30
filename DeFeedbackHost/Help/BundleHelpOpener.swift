//
//  BundleHelpOpener.swift
//  DeFeedbackHost
//
//  The real `HelpOpening` (contract: HelpOpening.swift, spec: docs/help-spec.md). It opens the Help Book that was
//  built into the app, and falls back to the website when this build has none.
//  The three things that touch the system are closures, so tests can see what it would do without opening anything.
//
import AppKit

@MainActor
final class BundleHelpOpener: HelpOpening {

    private let bookIsInstalled: () -> Bool
    private let openBook: (_ anchor: String, _ book: String) -> Void
    private let openURL: (URL) -> Void

    init(bookIsInstalled: @escaping () -> Bool = { BundleHelpOpener.bookExists(in: .main) },
         openBook: @escaping (String, String) -> Void = { NSHelpManager.shared.openHelpAnchor($0, inBook: $1) },
         openURL: @escaping (URL) -> Void = { NSWorkspace.shared.open($0) }) {
        self.bookIsInstalled = bookIsInstalled
        self.openBook = openBook
        self.openURL = openURL
    }

    func openHelp(anchor: String) {
        if bookIsInstalled() {
            openBook(anchor, HelpLocations.bookName)
        } else {
            openOnlineHelp(anchor: anchor)
        }
    }

    func openOnlineHelp(anchor: String) {
        openURL(HelpLocations.onlineURL(anchor: anchor))
    }

    /// Whether `bundle` contains the Help Book (it is added by the "Build Help Book" step of an archive).
    nonisolated static func bookExists(in bundle: Bundle) -> Bool {
        guard let resources = bundle.resourceURL else { return false }
        return FileManager.default.fileExists(atPath: resources.appending(path: HelpLocations.bookFolder).path)
    }
}
