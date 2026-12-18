// AppVersion.swift
//
// Reads the app's version and build number from its bundle so the About
// screen always shows the version that is actually installed.

import Foundation

/// The installed version of the app, as set in the Xcode project.
enum AppVersion {
    /// The marketing version, for example "2.14".
    static var marketing: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–"
    }

    /// The build number, for example "33".
    static var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "–"
    }
}
