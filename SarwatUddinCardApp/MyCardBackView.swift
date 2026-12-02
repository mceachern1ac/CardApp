//
//  MyCardBackView.swift
//  CardApp
//
//  Created by Sarwat Uddin on 11/30/26.
//

import SwiftUI
import SwiftData
import PhotosUI

struct MyCardBackView: View {
    @State private var selectedCardColor: Color = .gray
    @State private var isTapped = false
    @State private var userTitleText : String = ""

    
    var body: some View {
        HStack {
                selectedCardColor
                .cornerRadius(50)
                .frame(width: 350 , height: 600)
                .onTapGesture {
             
                }
                .overlay {
                    TextField("uu", text: $userTitleText)
                    ColorPicker("", selection: $selectedCardColor) // Needs to be moved to editor
                }
        }
    }
}

#Preview {
    MyCardBackView()
}
