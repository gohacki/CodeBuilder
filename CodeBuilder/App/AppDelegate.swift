//
//  AppDelegate.swift
//  CodeBuilder
//
//  Created by Miro Gohacki on 11/17/24.
//

import UIKit
import FirebaseCore

// AppDelegate manages app lifecycle events
final class AppDelegate: NSObject, UIApplicationDelegate {
    // runs when the app is launched
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        FirebaseApp.configure() // sets up Firebase for the app
        return true
    }
}
