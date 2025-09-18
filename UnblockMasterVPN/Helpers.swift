//
//  Helpers.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 6.10.2024.
//
import Foundation
import SwiftUI
import SwiftyUserDefaults
import SwiftyJSON
import StoreKit

let IOS_SECRET_KEY = "tOcCKOWNYMovA2hl7wHTCHD9L5hh6rtp"

public func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
    switch result {
    case .unverified(_, let error):
        throw error
    case .verified(let safe):
        return safe
    }
}

private func listenForTransactions() -> Task<Void, Error> {
    return Task.detached {
        for await result in SKTransaction.updates {
            do {
                let transaction = try checkVerified(result)
                Defaults[\.isPremium] = true
                await transaction.finish()
            } catch {
            }
        }
    }
}
typealias SKTransaction = StoreKit.Transaction

func refreshPurchasedProducts(completion: @escaping (Bool) -> Void) async {
    for await result in Transaction.currentEntitlements {
        guard case .verified(let transaction) = result else { continue }
        if transaction.revocationDate == nil {
            //print("Restored:")
            //print(transaction.productID)
            // Defaults[\.isPremium] = true
            completion(true)
        } else {
            //print("Cancelled:")
            //print(transaction.productID)
            // Defaults[\.isPremium] = false
            completion(false)
        }
    }
}

func connectionCheck(url: URL, action: String, connectionID: String, completion: @escaping (Bool) -> Void) {
    guard Defaults[\.connectionId] != nil else {
        //print("connectionId is nil")
        return
    }
    guard Defaults[\.connectionId] == connectionID else {
        //print("connectionId is not equals to defaults")
        //print("defaults: \(Defaults[\.connectionId] ?? "nuk")")
        //print("connectionID: \(connectionID)")
        return
    }
    
    let queue = DispatchQueue(label: "URLConnectivityChecker")
    var request = URLRequest(url: url)
    request.addValue(iosUniqueID(), forHTTPHeaderField: "X-USER")
    request.addValue(action, forHTTPHeaderField: "X-ACTION")
    request.addValue("ios", forHTTPHeaderField: "X-PLATFORM")
    request.addValue(connectionID, forHTTPHeaderField: "X-CONN")

    URLSession.shared.dataTask(with: request) { data, response, error in
        queue.async {
            if let error = error {
                print("Error connecting to \(url): \(error.localizedDescription)")
                completion(false)
            } else if let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) {
                //print("Connected to \(url) successfully")
                
                guard let data = data else {
                    //print("Connection success, no data")
                    return completion(true)
                }
                //print("Connection success with json data")
                
                do {
                    let rootJSON = try JSON(data: data)
                    Defaults[\.connectivityUrls].removeAll()
                    let jsonUrls = rootJSON["urls"].arrayValue
                    for url in jsonUrls {
                        //("Add to defaults: \(url.stringValue)")
                        Defaults[\.connectivityUrls].append(url.stringValue)
                    }
                    //print("After connectivity urls json:")
                    for url in Defaults[\.connectivityUrls] {
                        print(url)
                    }
                    completion(true)
                } catch {
                    completion(true)
                }
            } else {
                //print("Failed to connect to \(url)")
                completion(false)
            }
        }
    }.resume()
}

func checkURLConnectivity(completion: @escaping (Bool) -> Void) {
    let queue = DispatchQueue(label: "URLConnectivityChecker")
    let group = DispatchGroup()
    var allFailed = true

    for url in Defaults[\.connectivityUrls] {
        print("Check URL Connectivity \(url)")
        group.enter()
        URLSession.shared.dataTask(with: URL(string: url)!) { data, response, error in
            if let error = error {
                print("Error connecting to \(url): \(error.localizedDescription)")
            } else if let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) {
                //print("Connected to \(url) successfully")
                allFailed = false
            } else {
                //print("Failed to connect to \(url)")
            }
            group.leave()
        }.resume()
    }

    group.notify(queue: queue) {
        completion(allFailed)
    }
}

func getCredentials(from urlString: String) -> [String: Any] {
    let creds = extractCredentials(from: urlString)
    let decoded = decodeBase64String(base64Encoded: creds!)
    let parts = decoded.split(separator: ":")
    
    let (hostname, port) = extractHostnameAndPort(from: urlString)
    
    var result: [String: Any] = [:]
    result["method"] = parts[0]
    result["password"] = parts[1]
    result["host"] = hostname
    result["port"] = port
        
    return result
}

func extractHostnameAndPort(from ssUrlString: String) -> (hostname: String, port: Int) {
    let url = URL(string: ssUrlString)
    return (url?.host ?? "", url?.port ?? 0)
}

func decodeBase64String(base64Encoded: String) -> String {
    let data = Data(base64Encoded: base64Encoded, options: .ignoreUnknownCharacters)!

    return String(data: data, encoding: .utf8)!
}

func extractCredentials(from ssUrlString: String) -> String? {
    guard let encodedUrl = ssUrlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
        return nil
    }

    guard let urlComponents = URLComponents(string: encodedUrl) else {
        return nil
    }

    guard let userInfoString = urlComponents.user else {
      return nil
    }

   return userInfoString
}

func encrypt(message: String, key: String) -> String {
    let messageData = Data(message.utf8)
    let keyData = Data(key.utf8)

    var encryptedData = Data()
    for i in 0..<messageData.count {
        let byte = messageData[messageData.index(messageData.startIndex, offsetBy: i)]
        let keyByte = keyData[keyData.index(keyData.startIndex, offsetBy: i % keyData.count)]
        let encryptedByte = byte ^ keyByte
        encryptedData.append(encryptedByte)
    }

    return encryptedData.base64EncodedString()
}

func decrypt(encryptedMessage: String, key: String) -> String {
    let encryptedData = Data(base64Encoded: encryptedMessage)

    let keyData = Data(key.utf8)

    var decryptedData = Data()
    for i in 0..<encryptedData!.count {
        let byte = encryptedData![encryptedData!.index(encryptedData!.startIndex, offsetBy: i)]
        let keyByte = keyData[keyData.index(keyData.startIndex, offsetBy: i % keyData.count)] // Repeat key if necessary

        let decryptedByte = byte ^ keyByte
        decryptedData.append(decryptedByte)
    }

    return String(decoding: decryptedData, as: UTF8.self)
}

func version() -> String {
    let dictionary = Bundle.main.infoDictionary!
    let version = dictionary["CFBundleShortVersionString"] as! String
    let build = dictionary["CFBundleVersion"] as! String
    let numeric = dictionary["CFBundleNumericVersion"] as! Int
    return "\(version)-\(build)-\(numeric)"
}

func iosUniqueID() -> String {
    return UIDevice.current.identifierForVendor!.uuidString
}

func isJailbroken() -> Bool {
    // Check for common jailbreak files and directories
    let pathsToCheck: [String] = [
        "/Applications/Cydia.app",
        "/Applications/FakeCarrier.app",
        "/Library/MobileSubstrate/MobileSubstrate.dylib",
        "/bin/bash",
        "/usr/sbin/sshd",
        "/usr/bin/sshd",
        "/private/var/lib/cydia",
        "/usr/libexec/sftp-server",
        "/private/var/root/Library"
    ]

    for path in pathsToCheck {
        if FileManager.default.fileExists(atPath: path) {
            return true
        }
    }

    // Check for specific environment variables
    if ProcessInfo().environment["DYLD_INSERT_LIBRARIES"] != nil ||
       ProcessInfo().environment["CYDIA_PATH"] != nil {
        return true
    }

    return false
}

func getDate() -> String {
    let date: Date = Date()
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZZZZZ"
    
    return formatter.string(from: date)
}

func getPayload() throws -> String {
    let date = getDate()
    return encrypt(message: date, key: IOS_SECRET_KEY)
}
