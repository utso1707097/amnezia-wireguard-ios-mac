//
//  SharedState.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 1.10.2024.
//

import SwiftUI
import NetworkExtension
import SwiftyUserDefaults
import SwiftyJSON
import Sentry
import AppTrackingTransparency
import AdSupport
import TenjinSDK


class SharedState: ObservableObject {
    @Published var isPremium = false
    @Published var selectedCountry: Country?
    @Published var connecting = false
    @Published var connected = false
    @Published var countries: [Country] = []
    @Published var orientation = ""
    private var statusObservationToken: AnyObject?
    private var connectionNameUnblocker = "UnblockMasterVPN"
    
    @Published var hasInternet = false
    private let monitor = NWPathMonitor()
    
    var tunnelsManager: TunnelsManager?
    var onTunnelsManagerReady: ((TunnelsManager) -> Void)?
    
    init() {
        self.monitorStart()
        setupApp()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            ATTrackingManager.requestTrackingAuthorization(completionHandler: { status in
                DispatchQueue.main.async {
                    print("Load TenjinDSK")
                    TenjinSDK.getInstance("ZKXBCBHWSFSGI5VRQVCBCPZYYAVPXVUZ")
                    TenjinSDK.connect()
                }
            })
        }
        
        self.onTunnelsManagerReady = { tunnelsManager in
            Task {
                await self.checkTunnelStatus()
            }
        }
        
        TunnelsManager.create { [weak self] result in
            guard let self = self else { return }

            switch result {
            case .failure(let error):
                print(error)
            case .success(let tunnelsManager):
                self.tunnelsManager = tunnelsManager
                tunnelsManager.activationDelegate = self
                self.onTunnelsManagerReady?(tunnelsManager)
                self.onTunnelsManagerReady = nil
            }
        }
    }
    
    func checkTunnelStatus() async -> Void {
        let tunnel = self.tunnelsManager!.tunnel(named: self.connectionNameUnblocker)
        if tunnel?.status == .active {
            if Defaults[\.country] != nil {
                if self.selectedCountry != Defaults[\.country] {
                    DispatchQueue.main.async {
                        self.selectedCountry = Defaults[\.country]
                    }
                }
            }
            else if Defaults[\.lastCountry] != nil {
                if self.selectedCountry != Defaults[\.lastCountry] {
                    DispatchQueue.main.async {
                        self.selectedCountry = Defaults[\.lastCountry]
                    }
                }
            }
            if self.connected != true {
                DispatchQueue.main.async {
                    self.connected = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
                    self.connected = true
                })
            }
            if !self.isPremium {
                print("Not premium, disconnecting...")
                await self.disconnect()
            }
        }
        else {
            DispatchQueue.main.async {
                if self.connected != false {
                    self.connected = false
                }
            }
        }
    }
        
    func monitorStart() {
        monitor.pathUpdateHandler = { path in
            DispatchQueue.main.async {
                self.hasInternet = path.status == .satisfied
            }
        }
        monitor.start(queue: DispatchQueue.global())
    }
        
    func setupApp() {
        if (self.selectedCountry == nil && Defaults[\.country] != nil) {
            DispatchQueue.main.async {
                self.selectedCountry = Defaults[\.country]
            }
        }
        
        SentrySDK.start { options in
            options.dsn = "https://d852ce14dd7f49b7b6c1fab4d9ba2bba@glitchtip.nameocean.org/12"
            options.debug = false
            options.tracesSampleRate = 0.02
            options.profilesSampleRate = 1.0
        }
        fetchCountries()
        
        NotificationCenter.default.addObserver(forName: UIDevice.orientationDidChangeNotification, object: nil, queue: nil) { note in
            guard let device = note.object as? UIDevice else {
                return
            }
            if device.orientation.isPortrait {
                self.orientation = "portrait"
            }
            else if device.orientation.isLandscape {
                self.orientation = "landscape"
            }
        }
    }
    
    func disconnect() async {
        if self.tunnelsManager != nil {
            let tunnel = self.tunnelsManager!.tunnel(named: self.connectionNameUnblocker)
            if tunnel?.status == .active {
                self.tunnelsManager?.startDeactivation(of: tunnel!)
            }
        }
    }
    
    func connectWG() async {
        print("connectWG ...")
        DispatchQueue.main.async {
            self.connecting = true
        }
        Defaults[\.country] = self.selectedCountry
        Defaults[\.lastCountry] = self.selectedCountry
        let connection = decrypt(encryptedMessage: self.selectedCountry!.awg, key: IOS_SECRET_KEY)
        
        var tunnelConfiguration: TunnelConfiguration?
        let dispatchGroup = DispatchGroup()
        dispatchGroup.enter()
        DispatchQueue.global(qos: .userInitiated).async {
            var parseError: Error?
            do {
                tunnelConfiguration = try TunnelConfiguration(fromWgQuickConfig: connection, called: self.connectionNameUnblocker)
            }
            catch let error {
                parseError = error
            }
            if parseError != nil {
                print("WG config parse error!!!")
                if let parseError = parseError as? WireGuardAppError {
                    print(parseError.alertText)
                } else {
                    print("Alert Bad Config Import Title")
                }
                DispatchQueue.main.async {
                    self.connecting = false
                    self.connected = false
                }
            }
            dispatchGroup.leave()
        }
        dispatchGroup.notify(queue: .main) {
            self.tunnelsManager?.add(tunnelConfiguration: tunnelConfiguration!) { result in
                switch result {
                case .failure(let error):
                    print("Error adding tunnel config")
                    print(error)
                    let tunnel = self.tunnelsManager!.tunnel(named: self.connectionNameUnblocker)
                    print("Tunnel conf:")
                    print(tunnelConfiguration!.asWgQuickConfig())
                    print("tunnel conf /")
                    self.tunnelsManager?.modify(tunnel: tunnel!, tunnelConfiguration: tunnelConfiguration!, onDemandOption: .off) { error in
                        if (error != nil) {
                            print("Modify error")
                            print(error as Any)
                        }
                        print("MOdified tunnel")
                        self.connect2WG()
                    }
                case .success:
                    print("Added tunnel config")
                    self.connect2WG()
                }
            }
        }
    }
    
    func connect2WG() {
        self.tunnelsManager!.reload()
        let tunnel = self.tunnelsManager!.tunnel(named: self.connectionNameUnblocker)
        self.tunnelsManager?.startActivation(of: tunnel!)
    }
        
    func addCountry(_ country: Country) {
        DispatchQueue.main.async {
            if let index = self.countries.firstIndex(of: country) {
                self.countries[index] = country
            } else {
                self.countries.append(country)
            }
        }
    }
    
    func fetchCountries(tryCount: Int = 0) {
        guard tryCount < 3 else {
            return
        }

        let lang: String = Bundle.main.preferredLocalizations.first ?? "en"
        
        var payload: String = ""
        do {
            payload = try getPayload()
        }
        catch let error {
            SentrySDK.capture(error: error)
        }
        
        guard let url = URL(string: "https://vpn.nameocean.net/api/v1/servers/") else { return }
        var request = URLRequest.init(url: url)
        request.addValue("ios", forHTTPHeaderField: "X-PLATFORM")
        request.addValue(iosUniqueID(), forHTTPHeaderField: "X-USER")
        request.addValue(version(), forHTTPHeaderField: "X-VERSION")
        request.addValue(lang, forHTTPHeaderField: "Accept-Language")
        request.addValue(payload, forHTTPHeaderField: "X-PAYLOAD")

        URLSession.shared.dataTask(with: request){ data, response, error in
            guard let data = data, error == nil else {
                if Defaults[\.countries].isEmpty {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        self.fetchCountries(tryCount: tryCount + 1)
                    }
                }
                else {
                    for country in Defaults[\.countries] {
                        self.addCountry(country)
                    }
                }
                return
            }
            
            let rootJSON = try? JSON(data: data)
            
            if rootJSON!["healthCheck"].exists() {
                Defaults[\.healthCheck] = rootJSON!["healthCheck"].boolValue
            }
            else {
                Defaults[\.healthCheck] = false
            }
            
            Defaults[\.countries].removeAll()
            let jsonCountries = rootJSON!["countries"]
            for (_, country):(String, JSON) in jsonCountries {
                let c = Country(id: country["country_code"].rawValue as! String,
                                name: country["country_name"].rawValue as! String,
                                capital: country["city"].rawValue as! String,
                                flag: country["flag"].rawValue as! String,
//                                key: country["key"].rawValue as! String,
                                awg: country["awg"].rawValue as! String,
                                premium: country["premium"].boolValue)
                self.addCountry(c)
                Defaults[\.countries].append(c)
                if self.selectedCountry == nil && c.id == "DE" {
                    Defaults[\.country] = c
                    DispatchQueue.main.async {
                        self.selectedCountry = c
                    }
                }
            }
        }.resume()
    }
}


extension SharedState: TunnelsManagerActivationDelegate {
    func tunnelActivationAttemptFailed(tunnel: TunnelContainer, error: TunnelsManagerActivationAttemptError) {
        print(error)
        print("tunnelActivationAttemptFailed: \(error)")
    }
    
    func tunnelDisconnected(tunnel: TunnelContainer) {
        print("Tunnel disconnected...")
        DispatchQueue.main.async {
            self.connecting = false
            self.connected = false
        }
    }

    func tunnelActivationAttemptSucceeded(tunnel: TunnelContainer) {
        // Nothing to do
        print("tunnelActivationAttemptSucceeded")
    }

    func tunnelActivationFailed(tunnel: TunnelContainer, error: TunnelsManagerActivationError) {
        print("tunnelActivationFailed: \(error)")
        print(error.alertText)
        print(error.localizedUIString)
        DispatchQueue.main.async {
            self.connecting = false
            self.connected = false
        }
    }

    func tunnelActivationSucceeded(tunnel: TunnelContainer) {
        // Nothing to do
        print("tunnelActivationSucceeded")
        DispatchQueue.main.async {
            self.connecting = false
            self.connected = true
        }
    }
}
