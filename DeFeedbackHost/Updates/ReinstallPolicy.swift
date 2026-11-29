//
//  ReinstallPolicy.swift
//  DeFeedbackHost
//
//  SOURCE OF TRUTH for the rules behind "Reinstall Latest" (issue #71). Spec: docs/updates-spec.md
//  (U25 to U28), tests: DeFeedbackHostTests/UpdateTests.swift. No Sparkle import here on purpose:
//  `SparkleUpdateEngine` adapts these rules to Sparkle's delegate hooks, and these stay unit-testable.
//
//  Why: Sparkle offers an item only when its build number is higher than the installed one, and our
//  build numbers are build timestamps, so a nightly installed after the latest pre-release makes that
//  pre-release look "older" and the channel switch says "up to date". A reinstall must offer the
//  newest item on the channel anyway. Sparkle needs two hooks for that: one picks the item
//  (`newestIndex`), and one makes its "is this newer?" test pass (`compare`).
//
//  Contract
//  - `newestIndex(of:)`: given the publish dates of the feed items that survived the channel filter,
//    in feed order, the index of the one to offer; nil for an empty list. Newest date wins; items with
//    no date lose to dated ones; ties and all-undated lists keep feed order (the earliest index).
//  - `compare(_:to:host:forcing:)`: Sparkle's version ordering. Not forcing, it is Sparkle's standard
//    ordering. Forcing, the installed (host) version on the left compares as older than anything, so
//    whatever item was picked counts as an update; every other pair stays standard.
//
import Foundation

enum ReinstallPolicy {

    /// Which of the channel's feed items to offer: see the contract above.
    static func newestIndex(of dates: [Date?]) -> Int? {
        var best: Int?
        for (index, date) in dates.enumerated() {
            guard let date else { continue }
            // Strictly newer only, so a tie keeps the earlier (feed-order) index.
            if let current = best, let currentDate = dates[current], date <= currentDate { continue }
            best = index
        }
        return best ?? (dates.isEmpty ? nil : 0)
    }

    /// The ordering Sparkle should use. `standard` is Sparkle's own comparison, passed in so this
    /// file needs no Sparkle types.
    static func compare(_ lhs: String,
                        to rhs: String,
                        host: String,
                        forcing: Bool,
                        standard: (String, String) -> ComparisonResult) -> ComparisonResult {
        if forcing, lhs == host { return .orderedAscending }
        return standard(lhs, rhs)
    }
}
