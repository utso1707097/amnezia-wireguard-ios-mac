//
//  Defaults.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 6.10.2024.
//
import Foundation
import SwiftyUserDefaults

//enum VPNMode: String, CaseIterable, Identifiable, DefaultsSerializable {
//    case faster, unblocker
//    var id: Self { self }
//}

extension DefaultsKeys {
    var isPremium: DefaultsKey<Bool> { .init("isPremium", defaultValue: false) }
    var country: DefaultsKey<Country?> { .init("country") }
    var lastCountry: DefaultsKey<Country?> { .init("lastCountry") }
    var connectionId: DefaultsKey<String?> { .init("connectionId") }
    var countries: DefaultsKey<[Country]> { .init("countries", defaultValue: []) }
    var healthCheck: DefaultsKey<Bool> { .init("healthCheck", defaultValue: false) }
    var connectivityUrls: DefaultsKey<[String]> { .init("connectivityUrls", defaultValue:["https://www.google.com/generate_204",
                      "https://connectivity-check.ubuntu.com/",
                      "https://httpbin.org/status/204"]) }

}
