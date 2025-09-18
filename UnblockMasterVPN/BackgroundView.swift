//
//  BackgroundView.swift
//  Unblock Master VPN
//
//  Created by Serdar Akarca on 2.10.2024.
//

import SwiftUI
import ParallaxSwiftUI

struct BackgroundView: View {
    
    var body: some View {
        VStack {
            Rectangle()
                .fill(Color.clear)
                .frame(width: UIScreen.main.bounds.width, height: 30)
                .edgesIgnoringSafeArea(.all)
                .opacity(0.7)
            ZStack(alignment: Alignment(horizontal: .center, vertical: .top)) {
                Image("world_map").resizable()
                    .frame(width: UIScreen.main.bounds.width + 100, height: 300)
                    .edgesIgnoringSafeArea(.all)
                    .opacity(0.6)
                    .tint(Color(red: 0.5, green: 0.5, blue: 0.5))
                    .parallax(amount: 18)
            }
            Spacer()
            ZStack(alignment: Alignment(horizontal: .center, vertical: .bottom)) {
                Image("mainbg").resizable()
                    .frame(width: UIScreen.main.bounds.width, height: 300)
                    //.edgesIgnoringSafeArea(.all)
                    .opacity(0.6)
                    .tint(Color(red: 0.5, green: 0.5, blue: 0.5))
                    .parallax(amount: 18)
            }
        }
        .background(Color(red: 0.1725, green: 0.2118, blue: 0.2275))
    }
}

#Preview {
    BackgroundView()
}


