//
//  ContentView.swift
//  CardApp
//
//  Created by Sarwat Uddin on 12/1/26.
//

import SwiftUI
import SwiftData
import PhotosUI

struct ContentView: View {
    @State private var MyCards:[CardProfile] = [CardProfile(cardTitle: "Card Title")]
    @State private var selectedCardIndex = 0
    @AppStorage("savedCardsData") private var savedCardsData: Data = Data()
    
    
    var body: some View {
        VStack {
            HStack {
                Text("My Cards")
                    .font(.largeTitle.bold())
                
                Spacer()
                
                Button {
                    let newCard = CardProfile(cardTitle: "Card #\(MyCards.count + 1)")
                    MyCards.append(newCard)
                    selectedCardIndex = MyCards.count - 1
                    savedCardsData = (try? JSONEncoder().encode(MyCards)) ?? Data()
                }
                label: {
                    Image(systemName: "plus")
                        .font(.title2.bold())
                        .padding(12)
                        .background(Color(.systemGray5))
                        .clipShape(Circle())
                        .contentShape(Circle())
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach($MyCards) { $card in
                        MyCardView(card: $card)
                    }
                }
                .padding(.horizontal, 20)
            }
            
            .onAppear {
                if let decoded = try? JSONDecoder().decode([CardProfile].self, from: savedCardsData), !decoded.isEmpty {
                    MyCards = decoded
                }
            }
                    .onChange(of: MyCards) {
                        savedCardsData = (try? JSONEncoder().encode(MyCards)) ?? Data()
                    }
            }
        }
    }
  

#Preview {
    ContentView()
}
