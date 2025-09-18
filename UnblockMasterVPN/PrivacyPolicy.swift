//
//  PrivacyPolicy.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 12.09.2024.
//

import SwiftUI

struct PrivacyPolicy: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Button(String(localized: "Close")) {
                        dismiss()
                    }
                    Text(String(localized: "Yuix Networks Privacy Policy"))
                        .font(.title)
                        .fontWeight(.bold)
                        .padding(.top)

                    Text(String(localized: "This Privacy Policy describes how Yuix Networks treats user data in our apps, Lifetime Premium VPN and Unblock Master."))

                    Text(String(localized: "Top Priority: Data Security"))
                        .font(.headline)
                        .padding(.top)
                    Text(String(localized: "Yuix Networks guarantees a strict no-logs policy. This means your activities using our VPN services are not monitored, recorded, logged, stored, or passed to any third party. We do not collect any Personal Information (name, email, address, phone number, billing information) when you use our apps."))
                        .font(.subheadline)

                    Text(String(localized: "No-Logs Policy Explained"))
                        .font(.headline)
                        .padding(.top)
                    Text(String(localized: "From the moment you connect to our VPN, your internet data becomes encrypted and invisible to governments, ISPs, third-party snoopers, and even Yuix Networks. We have a strict no-logs policy regarding online user activity."))
                        .font(.subheadline)

                    Text(String(localized: "Policy Changes"))
                        .font(.headline)
                        .padding(.top)
                    Text(String(localized: "We reserve the right to update this Privacy Policy at any time.  Please review it periodically to stay informed."))
                        .font(.subheadline)

                    Text(String(localized: "Contact Us"))
                        .font(.headline)
                        .padding(.top)
                    Text(String(localized: "If you have any questions regarding data protection, please contact us at info@yuix.org"))
                        .font(.subheadline)

                    Text("About Yuix Networks")
                        .font(.headline)
                        .padding(.top)
                    Text(String(localized: "Unblock Master is developed by Yuix Networks. Our mission is to promote a healthy, open internet. We strive to provide quality VPN services at reasonable prices.  Your privacy is our priority, and none of our apps or services log any personal data."))
                        .font(.subheadline)
                }.padding()
            }
        }
    }
}

#Preview {
    PrivacyPolicy()
}
