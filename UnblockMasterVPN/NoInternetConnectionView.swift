//
//  NoInternetConnectionView.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 3.09.2024.
//

import SwiftUI

struct NoInternetConnectionView: View {
    var body: some View {
        VStack {
            Image(systemName: "wifi.slash")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .foregroundColor(.gray)
                .padding(.all)
                .scaledToFill()
                .frame(width: UIScreen.main.bounds.width / 2, height: UIScreen.main.bounds.width / 2)

            Text(String(localized: "No Internet Connection"))
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.gray)
                .padding()

            Text(String(localized: "Please check your network settings and try again."))
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
    }
}

#Preview {
    NoInternetConnectionView()
}
