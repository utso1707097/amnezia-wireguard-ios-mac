//
//  Options.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 7.10.2024.
//
import SwiftUI
import Foundation
import StoreKit
import SwiftyUserDefaults

struct OptionsView: View {
    @State private var showingSignIn = false
    @State private var showPrivacyPolicy = false
    @State private var showTermsOfUse = false
    @EnvironmentObject var sharedState: SharedState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            VStack(alignment: .center) {
                Spacer().frame(width: 200, height: 15)
                HStack {
                    Spacer().frame(width: 30, height: 40)
                    VStack(alignment: .leading){
                        Button(action: {
                            dismiss()
                        }, label: {
                            HStack {
                                Image(systemName: "xmark.square")
                                Text("Close")
                            }
                        }).foregroundStyle(.orange)
                    }
                    Spacer()
                }
                HStack(){
                    Image("shield")
                        .resizable()
                        .frame(width:40, height:40)
                    Text("Unblock Master VPN")
                }
                .subscriptionStatusTask(for: "20453803") { taskState in
                    if let value = taskState.value {
                        sharedState.isPremium = !value
                            .filter { $0.state != .revoked && $0.state != .expired }
                            .isEmpty
                    } else {
                        sharedState.isPremium = false
                    }
                    if !sharedState.isPremium {
                        await self.sharedState.disconnect()
                    }
                }
                if sharedState.isPremium {
                    Text(String(localized: "🔓 You are a premium user.")).foregroundStyle(.white)
                }
                
                List {
                    if !sharedState.isPremium {
                        Button {
                            Task {
                                do {
                                    try await AppStore.sync()
                                } catch {
                                    print(error)
                                }
                            }
                        } label: {
                            Text(String(localized: "Restore Purchases")).foregroundStyle(.orange)
                        }
                    }
                    Button(String(localized: "Privacy and Policy")) {
                        // Open privacy and policy page or website
                        showPrivacyPolicy = true
                    }.foregroundStyle(.orange)
                    Button(String(localized: "Terms of Use")) {
                        // Open terms and conditions page or website
                        showTermsOfUse = true
                    }.foregroundStyle(.orange)
                    ShareLink(item: URL(string: "https://apps.apple.com/us/app/unblock-master-vpn-hotspot/id1384170220")!) {
                        Label(String(localized: "Share"), systemImage: "square.and.arrow.up")
                    }.foregroundStyle(.orange)
                }
                .sheet(isPresented: $showPrivacyPolicy) {
                    PrivacyPolicy()
                }
                .sheet(isPresented: $showTermsOfUse) {
                    TermsOfUse()
                }
                
                Text("v2.0")
            }
        }.navigationViewStyle(.stack)
    }
}

#Preview {
    OptionsView().environmentObject(SharedState())
}
