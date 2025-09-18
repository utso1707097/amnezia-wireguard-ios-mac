//
//  Countries.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 6.10.2024.
//

import SwiftUI
import SwiftyUserDefaults

struct Countries: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var sharedState: SharedState
        
    var body: some View {
        List {
            ForEach(sharedState.countries) { (country: Country) in
                HStack {
                    Text(country.flag)
                        .font(.system(size: 48))
                    VStack(alignment: .leading) {
                        Text(country.name)
                            .font(.headline)
                        Text(country.capital)
                            .font(.subheadline)
                    }
                    Spacer()
                    if (sharedState.selectedCountry == country) {
                        Image(systemName: "checkmark.shield.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 28, height: 28)
                            .foregroundColor(.green)
                            .symbolEffect(.pulse.wholeSymbol)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if sharedState.selectedCountry! != country {
                        Defaults[\.country] = country
                        self.sharedState.selectedCountry = country
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            dismiss()
                        }
                        if self.sharedState.isPremium {
                            self.sharedState.connected = false
                            self.sharedState.connecting = true
                            Task {
                                await self.sharedState.disconnect()
                                await self.sharedState.connectWG()
                            }
                        }
                    }
                    else {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    Countries().environmentObject(SharedState())
}
