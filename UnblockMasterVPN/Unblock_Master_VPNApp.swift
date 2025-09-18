//
//  Unblock_Master_VPNApp.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 1.10.2024.
//

import SwiftUI

@main
struct Unblock_Master_VPNApp: App {
    @StateObject var sharedState = SharedState()
    // @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(sharedState)
        }
    }
}

//class AppDelegate: NSObject, UIApplicationDelegate {
//    func applicationWillTerminate(_ application: UIApplication) {
//
//    }
//}
