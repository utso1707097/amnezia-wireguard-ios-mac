//
//  WorldMapView.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 2.10.2024.
//

import SwiftUI
import ParallaxSwiftUI

struct WorldMapView: View {
    var body: some View {
        VStack() {
            Image("world_map")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: .infinity)
                .edgesIgnoringSafeArea(.all)
                .opacity(0.6)
                .tint(Color(red: 0.5, green: 0.5, blue: 0.5))
            Image("mainbg")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxHeight: .infinity)
                //.frame(width: UIScreen.main.bounds.width)
                .edgesIgnoringSafeArea(.all)
                .opacity(0.6)
                .tint(Color(red: 0.5, green: 0.5, blue: 0.5))
        }
        .background(Color(red: 0.1725, green: 0.2118, blue: 0.2275))
        .parallax(amount: 30)
        .edgesIgnoringSafeArea(.all)
    }
}

#Preview {
    WorldMapView()
}
