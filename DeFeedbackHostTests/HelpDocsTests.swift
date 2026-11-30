//
//  HelpDocsTests.swift
//  DeFeedbackHostTests
//
//  Covers docs/help-spec.md (H1 to H7): the help source, the app's Help Book wiring and the help opener.
//  The HTML build itself runs in the `help-build` CI job.
//
//  - Tests initially created with AI with human edits, but all reviewed by human

import Foundation
import Testing

@testable import DeFeedbackHost

@MainActor
struct HelpDocsTests {

    private let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()

    private func read(_ path: String) throws -> String {
        try String(contentsOf: root.appending(path: path), encoding: .utf8)
    }

    private func pages() throws -> [(name: String, text: String)] {
        let folder = root.appending(path: "help/src")
        return try FileManager.default.contentsOfDirectory(atPath: folder.path)
            .filter { $0.hasSuffix(".md") }
            .sorted()
            .map { ($0, try String(contentsOf: folder.appending(path: $0), encoding: .utf8)) }
    }

    private var allHelpText: String {
        ((try? pages()) ?? []).map(\.text).joined(separator: "\n")
    }

    // MARK: H1, H2: the source

    @Test("H1: every page has front matter with title, order and summary, and there is a contents page")
    func pagesHaveFrontMatter() throws {
        let all = try pages()
        #expect(all.contains { $0.name == "index.md" }, "help/src/index.md (the contents page) is missing")
        #expect(all.count >= 10)
        for page in all {
            let parts = page.text.components(separatedBy: "\n---\n")
            #expect(page.text.hasPrefix("---\n") && parts.count >= 2, "\(page.name): no front matter")
            let front = parts.first ?? ""
            for key in ["title:", "order:", "summary:"] {
                #expect(front.contains("\n\(key)"), "\(page.name): front matter lacks \(key)")
            }
        }
    }

    @Test("H2: page links resolve to pages and images exist in docs/images")
    func linksAndImagesResolve() throws {
        let names = Set(try pages().map(\.name))
        let link = try Regex(#"\]\(([^)\s]+)\)"#)
        for page in try pages() {
            for match in page.text.matches(of: link) {
                let target = String(match.output[1].substring ?? "")
                if target.hasPrefix("http") || target.hasPrefix("#") { continue }
                if target.hasPrefix("images/") {
                    let file = String(target.dropFirst("images/".count))
                    #expect(FileManager.default.fileExists(atPath: root.appending(path: "docs/images/\(file)").path),
                            "\(page.name): image \(target) is not in docs/images")
                } else {
                    let name = target.components(separatedBy: "#")[0]
                    #expect(names.contains(name), "\(page.name): link to \(target) is not a page")
                }
            }
        }
    }

    // MARK: H3: the help names what the app shows

    /// Labels the help explains. Add a new setting's label here when you add it to the app.
    private static let labels = [
        "Launch at login", "Restart after a crash", "Auto-run host on application startup",
        "Prevent sleep and screen saver", "Start new instances muted", "Start new instances bypassed",
        "Allow the shutdown command", "Test mode (don't really shut down)", "Shutdown phrase",
        "Check for updates automatically", "Reinstall Latest", "Check Now", "Update Now",
        "Enable web server", "Require sign-in",
        "Allow unauthenticated from localhost (i.e. Stream Deck connections)",
        "Multi-core parallel rendering", "Install/Update Stream Deck Plugin", "Update the plugin automatically",
        "Open System Settings", "Relaunch Now", "Dismiss", "Bypass", "Mute", "Input channel", "Output channel",
    ]

    /// Warnings the app can show, word for word.
    private static let warnings = [
        "Microphone access is off, so DeFeedbackHost can't route audio input through the plug-ins.",
        "Local Network access is off, so other devices can't reach the web control page.",
        "Launch permissions need approval, so launch at login and restart after a crash won't work.",
        "Automation access for System Events is off, so the shutdown command can't shut this Mac down.",
        "This copy was started outside the system's launch service, so a crash won't restart it yet.",
        "Test mode is on: shutdown commands are accepted but the Mac stays up.",
        "The phrase can't be empty. The last saved phrase is still in use.",
    ]

    private func appSource() throws -> String {
        let folder = root.appending(path: "DeFeedbackHost")
        let files = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil)?
            .compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" } ?? []
        return try files.map { try String(contentsOf: $0, encoding: .utf8) }.joined(separator: "\n")
    }

    @Test("H3: the controls the help explains exist in the app and are in the help")
    func controlLabelsAreExplained() throws {
        let source = try appSource()
        let help = allHelpText
        for label in Self.labels {
            #expect(source.contains("\"\(label)\""), "'\(label)' is no longer a label in the app: update the help and this list")
            #expect(help.contains(label), "the help never mentions '\(label)'")
        }
    }

    @Test("H3: the warnings the help explains exist in the app and are in the Troubleshooting page")
    func warningsAreExplained() throws {
        let source = try appSource()
        let troubleshooting = try read("help/src/troubleshooting.md")
        for warning in Self.warnings {
            #expect(source.contains(warning), "'\(warning)' is no longer shown by the app: update the help and this list")
            #expect(troubleshooting.contains(warning), "Troubleshooting never explains '\(warning)'")
        }
    }

    // MARK: H4: the Help Book is part of the app

    @Test("H4: the app declares the Help Book that the build makes")
    func appDeclaresTheHelpBook() throws {
        let data = try Data(contentsOf: root.appending(path: "DeFeedbackHost/Updates/SparkleInfo.plist"))
        let plist = try #require(try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
        #expect(plist["CFBundleHelpBookFolder"] as? String == HelpLocations.bookFolder)
        #expect(plist["CFBundleHelpBookName"] as? String == HelpLocations.bookName)
        let build = try read("help/build.mjs")
        #expect(build.contains("BOOK_ID = '\(HelpLocations.bookName)'"), "the book's identifier differs between build.mjs and the app")
        #expect(build.contains("BOOK_FOLDER = '\(HelpLocations.bookFolder)'"))
    }

    @Test("H4: an archive builds the Help Book before the DMG, CI checks it, and a release needs it")
    func archiveBuildsTheHelpBook() throws {
        let project = try read("DeFeedbackHost.xcodeproj/project.pbxproj")
        let help = try #require(project.range(of: "/* Build Help Book */,"))
        let dmg = try #require(project.range(of: "/* Create DMG */,"))
        #expect(help.lowerBound < dmg.lowerBound, "the Help Book must be built before Create DMG so it is signed with the app")
        #expect(project.contains("scripts/build-help.sh"))
        #expect(try read("scripts/ci/verify-release.sh").contains("search.helpindex"))
        #expect(try read(".github/workflows/ci.yml").contains("the app has no Help Book"))
    }

    // MARK: H5: opening help

    @Test("H5: with a Help Book installed, it opens the book at the page")
    func opensTheBook() {
        var opened: [(String, String)] = []
        var urls: [URL] = []
        let opener = BundleHelpOpener(bookIsInstalled: { true }, openBook: { opened.append(($0, $1)) }, openURL: { urls.append($0) })
        opener.openHelp(anchor: "shutdown")
        #expect(opened.count == 1)
        #expect(opened.first?.0 == "shutdown")
        #expect(opened.first?.1 == HelpLocations.bookName)
        #expect(urls.isEmpty)
    }

    @Test("H5: without a Help Book it opens the same page on the website")
    func fallsBackToTheWebsite() {
        var opened = 0
        var urls: [URL] = []
        let opener = BundleHelpOpener(bookIsInstalled: { false }, openBook: { _, _ in opened += 1 }, openURL: { urls.append($0) })
        opener.openHelp(anchor: "first-run")
        #expect(opened == 0)
        #expect(urls == [URL(string: "https://eklynx.github.io/LynxDeFeedbackHost/help/first-run.html")!])
    }

    @Test("H5: Online Help opens the website even when the book is installed")
    func onlineHelpAlwaysOpensTheWebsite() {
        var opened = 0
        var urls: [URL] = []
        let opener = BundleHelpOpener(bookIsInstalled: { true }, openBook: { _, _ in opened += 1 }, openURL: { urls.append($0) })
        opener.openOnlineHelp(anchor: HelpLocations.contentsAnchor)
        #expect(opened == 0)
        #expect(urls == [HelpLocations.onlineURL(anchor: "index")])
    }

    // MARK: H6, H7: publishing and CI

    @Test("H6: the website publish replaces only help/ and the branch README, in its own group")
    func publishTouchesOnlyHelp() throws {
        let workflow = try read(".github/workflows/help.yml")
        #expect(workflow.contains("group: help-publish"))
        #expect(!workflow.contains("group: release"))
        #expect(workflow.contains("'help/**'"))
        #expect(workflow.contains("git add -A help README.md"))
        #expect(!workflow.contains("git add appcast"), "the help publish must not stage the appcast")
        #expect(workflow.contains("rm -rf help"))
    }

    @Test("H7: CI builds the help and Dependabot watches it")
    func ciBuildsTheHelp() throws {
        let ci = try read(".github/workflows/ci.yml")
        #expect(ci.contains("help-build:"))
        #expect(ci.contains("needs: [app-build-test, dmg-smoke, swiftlint, help-build]"))
        #expect(try read(".github/dependabot.yml").contains("directory: /help"))
    }
}
