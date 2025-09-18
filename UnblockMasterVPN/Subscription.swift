//
//  Subscription.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 10.09.2024.
//

import SwiftUI
import StoreKit
import SwiftyUserDefaults

struct Subscription: View {
    @EnvironmentObject var sharedState: SharedState
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        SubscriptionStoreView(productIDs:  ["unblockyearlysub", "unblockmonthly", "unblockweekly"])
            .storeButton(.visible, for: .restorePurchases, .policies)
            .subscriptionStoreControlStyle(.buttons)
            .subscriptionStoreButtonLabel(.multiline)
            .subscriptionStorePolicyDestination(for: .privacyPolicy) {
                PrivacyPolicy()
            }
            .subscriptionStorePolicyDestination(for: .termsOfService) {
                TermsOfUse()
            }
            .onInAppPurchaseCompletion { product, result in
                if case .success(.success(let transaction)) = result {
                    sharedState.isPremium = true
                    dismiss()
                    Task {
                        await sharedState.connectWG()
                    }
                }
            }
    }
}

#Preview {
    Subscription()
}
