//
//  Log.swift
//  CodeBuilder
//

import os
import Foundation

extension Logger {
    /// Shared logger for real errors (Firebase failures, missing resources).
    static let app = Logger(subsystem: Bundle.main.bundleIdentifier ?? "CodeBuilder", category: "App")
}
