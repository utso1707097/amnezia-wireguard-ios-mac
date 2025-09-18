//
//  ContentView.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 1.10.2024.
//

import SwiftUI
import Lottie


struct ContentView: View {
    @EnvironmentObject var sharedState: SharedState
    @State private var showCountries = false
    @State private var showOptions = false
    @State private var showSubscription = false
    
    func getOpacity(status: Bool) -> Double {
        if status {
            return 1.0
        }
        else {
            return 0.0
        }
    }
    
    func getButtonColor() -> Color {
        if sharedState.connected {
            return Color(red: 0.9882, green: 0.9686, blue: 0.7255)
        }
        return Color(red: 0.3922, green: 0.7294, blue: 0.9098)
    }
    
    var body: some View {
        ZStack(alignment: Alignment(horizontal: .leading, vertical: .top)) {
            WorldMapView()
            //if sharedState.hasInternet {
                HStack {
                    if sharedState.orientation == "landscape" {
                        Spacer()
                        ZStack(alignment: Alignment(horizontal: .center, vertical: .center)) {
                            
                            Image("blueglobe")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 340, height: 340)
                                .opacity(getOpacity(status: !sharedState.connected))
                                .animation(.easeInOut(duration: 1.2), value: sharedState.connected)
                            Image("lightning")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 340, height: 340)
                                .opacity(getOpacity(status: self.sharedState.connected))
                                .animation(.easeInOut(duration: 1.2), value: !sharedState.connected)
                                .foregroundColor(Color(red: 0.9725, green: 0.8549, blue: 0.3569))
                            if sharedState.connecting {
                                LottieView(animation: .named("circle"))
                                    .playing(loopMode: .loop)
                                    .frame(width: 472, height: 472)
                                    .padding(.leading, 15)
                            }
                        }
                        .frame(width:340, height: 340)
                    }
                    VStack(alignment: .center) {
                        Spacer()
                        if sharedState.connecting {
                            Text(String(localized: "Connecting..."))
                                .foregroundColor(.white)
                                .padding(.horizontal, 30)
                                .padding(.vertical, 13)
                                .background(.black.opacity(0.5))
                                .cornerRadius(30)
                        }
                        else {
                            if sharedState.connected {
                                Text(String(localized: "You are connected"))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 30)
                                    .padding(.vertical, 13)
                                    .background(.black.opacity(0.5))
                                    .cornerRadius(30)
                            }
                            else {
                                Text(String(localized: "You are NOT connected"))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 30)
                                    .padding(.vertical, 13)
                                    .background(.black.opacity(0.5))
                                    .cornerRadius(30)
                            }
                        }
                        
                        Spacer().frame(width: 100, height: 20)
                        if sharedState.orientation != "landscape" {
                            ZStack(alignment: Alignment(horizontal: .center, vertical: .center)) {
                                
                                Image("blueglobe")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 340, height: 340)
                                    .opacity(getOpacity(status: !sharedState.connected))
                                    .animation(.easeInOut(duration: 1.2), value: sharedState.connected)
                                Image("lightning")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 340, height: 340)
                                    .opacity(getOpacity(status: self.sharedState.connected))
                                    .animation(.easeInOut(duration: 1.2), value: !sharedState.connected)
                                    .foregroundColor(Color(red: 0.9725, green: 0.8549, blue: 0.3569))
                                if sharedState.connecting {
                                    LottieView(animation: .named("circle"))
                                        .playing(loopMode: .loop)
                                        .frame(width: 472, height: 472)
                                        .padding(.leading, 15)
                                }
                            }
                            .frame(width:340, height: 340)
                        }
                        
                        Spacer().frame(width: 100, height: 20)
                        
                        Button {
                            showCountries = true
                        } label: {
                            HStack {
                                Image(systemName: "chevron.up.chevron.down")
                                    .foregroundColor(.white)
                                if (sharedState.selectedCountry != nil) {
                                    Text(sharedState.selectedCountry!.flag)
                                        .font(.system(size: 36))
                                    Text(sharedState.selectedCountry!.name)
                                        .font(.system(size: 24))
                                        .foregroundColor(.white)
                                }
                                else {
                                    Text("🇩🇪")
                                        .font(.system(size: 36))
                                    Text(String(localized: "Germany"))
                                        .font(.system(size: 24))
                                        .foregroundColor(.white)
                                }
                            }
                            .foregroundColor(.black)
                            .padding(.vertical, 0)
                            .padding(.horizontal, 20)
                        }
                        .disabled(self.sharedState.countries.isEmpty || self.sharedState.connected)
                        .background(.white.opacity(0.3))
                        .controlSize(.regular)
                        .cornerRadius(40)
                        .sheet(isPresented: $showCountries) {
                            Countries()
                                .environmentObject(sharedState)
                        }
                        .sheet(isPresented: $showOptions) {
                            OptionsView().environmentObject(sharedState)
                        }
                        .sheet(isPresented: $showSubscription) {
                            Subscription()
                        }
                        
                        Spacer().frame(width: 100, height: 30)
                        
//                        Picker("VPN Mode", selection: $sharedState.selectedMode) {
//                                Text("🚀 Faster").tag(VPNMode.faster)
//                                Text("⛓️‍💥 Unblocker").tag(VPNMode.unblocker)
//                            }
//                        .pickerStyle(.segmented)
//                        .padding(.horizontal, 40)
//                        .disabled(self.sharedState.connected)
//                        
//                        Spacer().frame(width: 100, height: 30)
                        
                        Button {
                            if self.sharedState.connected {
                                self.sharedState.connected = false
                                Task {
                                    await sharedState.disconnect()
                                }
                            }
                            else {
                                if self.sharedState.isPremium {
                                    Task {
                                        await self.sharedState.connectWG()
                                    }
                                }
                                else {
                                    Task {
                                        await self.sharedState.connectWG()
                                    }
                                }
                            }
                        } label: {
                            Image(systemName: "network.badge.shield.half.filled")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 28, height: 28)
                                .foregroundColor(.white)
                                .symbolEffect(.pulse.wholeSymbol)
                            if sharedState.connected {
                                Text(String(localized: "DISCONNECT"))
                                    .foregroundColor(.white)
                                    .font(.system(size: 30, design: .rounded))
                            }
                            else if sharedState.connecting {
                                Text(String(localized: "CONNECTING"))
                                    .foregroundColor(.white)
                                    .font(.system(size: 30, design: .rounded))
                            }
                            else
                            {
                                Text(String(localized: "CONNECT"))
                                    .foregroundColor(.white)
                                    .font(.system(size: 30, design: .rounded))
                            }
                            
                        }
                        .disabled(self.sharedState.connecting)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 10)
                        .background(
                            LinearGradient(gradient: Gradient(colors: [Color(red: 0.1961, green: 0.2471, blue: 0.2588), Color(red: 0.102, green: 0.1333, blue: 0.1373)]), startPoint: .top, endPoint: .bottom)
                        )
                        .overlay(
                            Rectangle()
                                .stroke(Color(red: 0.0745, green: 0.0863, blue: 0.0902), lineWidth: 4)
                                .opacity(0.5)
                        )
                        .overlay(alignment: Alignment(horizontal: .leading, vertical: .top)) {
                            Image(systemName: "righttriangle.fill")
                                .foregroundColor(getButtonColor())
                                .rotationEffect(.degrees(-180))
                        }
                        .overlay(alignment: Alignment(horizontal: .trailing, vertical: .bottom)) {
                            Image(systemName: "righttriangle.fill")
                                .foregroundColor(getButtonColor())
                        }
                        
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                }
//            }
//            else {
//                NoInternetConnectionView()
//            }
            
            HStack {
                Spacer()
                Button(action: {
                    self.showOptions = true
                }) {
                    Image(systemName: "gearshape.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 30, height: 30)
                        .foregroundColor(.white)
                }
                .padding(.trailing, 20)
                .padding(.top)
            }
            
        }
        .background(Color(red: 0.1725, green: 0.2118, blue: 0.2275))
        .subscriptionStatusTask(for: "20453803") { taskState in
            if let value = taskState.value {
                self.sharedState.isPremium = !value
                    .filter { $0.state != .revoked && $0.state != .expired }
                    .isEmpty
            } else {
                self.sharedState.isPremium = false
            }
            if !self.sharedState.isPremium {
                await self.sharedState.disconnect()
            }
        }
        .accentColor(.yellow)
        .tint(Color(red: 0.4745, green: 0.7216, blue: 0.8902))
    }
}

#Preview {
    ContentView().environmentObject(SharedState())
}
