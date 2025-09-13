//
//  SwiftUIView644.swift
//  test_tcp2
//
//  Created by Student2 on 12.12.24.
//

import SwiftUI

struct CoinView: View {
    var name : String
    var adress : String
    var flow : Int // ???
    var img : UIImage
    var onButtonTap: (() -> Void)?
    var body: some View {
        HStack(spacing: 15) {
            
            // "crypto_coin_placeholder_64x64"
            Image(uiImage: img)
                           .resizable()
                           .cornerRadius(32)
                           .offset(x: 35, y: 0)
            Button(action: {
                onButtonTap?()
            }) {
                Text(name)
                    .foregroundColor(.white)
                                .padding()
                                .background(Color.blue) //
                                .cornerRadius(10)
                                .frame(minWidth: 125.0, maxWidth: .infinity, minHeight: 64.0, maxHeight: 64.0)
            }
        }
    }
}


//#Preview {
 //   CoinView(name:"BTC",adress:"Afajfusfus",flow:30) //????
//}
