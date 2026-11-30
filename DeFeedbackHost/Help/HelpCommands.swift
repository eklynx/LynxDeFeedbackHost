//
//  HelpCommands.swift
//  DeFeedbackHost
//
//  The app's Help menu (spec: docs/help-spec.md, H5). The system adds its search field to the Help menu itself, and
//  searches the Help Book's index.
//
import SwiftUI

struct HelpCommands: Commands {

    /// Nil means the real opener, made when a menu item is used (a menu item's action runs on the main actor).
    private let opener: HelpOpening?

    init(opener: HelpOpening? = nil) {
        self.opener = opener
    }

    var body: some Commands {
        CommandGroup(replacing: .help) {
            Button("DeFeedback Host Help") { (opener ?? BundleHelpOpener()).openHelp(anchor: HelpLocations.contentsAnchor) }
                .keyboardShortcut("?", modifiers: .command)
            Button("Online Help") { (opener ?? BundleHelpOpener()).openOnlineHelp(anchor: HelpLocations.contentsAnchor) }
            Divider()
            Button("Report a Problem…") { NSWorkspace.shared.open(HelpLocations.issues) }
        }
    }
}
