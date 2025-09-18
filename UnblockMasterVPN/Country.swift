//
//  Country.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 1.10.2024.
//

import Foundation
import SwiftyUserDefaults
import SwiftyJSON

struct Country: Equatable, Identifiable, Hashable, Codable, DefaultsSerializable {
    var id: String = ""
    var name: String = ""
    var capital: String = ""
    var flag: String = ""
    var key: String = ""
    var awg: String = ""
    var premium: Bool = false
    
    static func == (lhs: Country, rhs: Country) -> Bool {
        return lhs.id == rhs.id
    }
}
