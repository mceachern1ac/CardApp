import SwiftUI
import SwiftData
import PhotosUI

struct MyCardView: View {
    @State private var selectedCardColor: Color = .gray
    @State private var isTapped = false
    @Binding var card: CardProfile

    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 50)
                .fill(selectedCardColor)
                .frame(width: 350 , height: 600)
            ColorPicker("", selection: $selectedCardColor)
            
            if !card.cardFlipped {
                VStack {
                    TextField("Card Title", text: $card.cardTitle)
                        .font(.title.bold())
                    Rectangle()
                        .fill(.white)
                        .frame(width: 280, height: 340)
                }
            }
            else {
                VStack {
                    TextField("Insert Name Here*", text: $card.userName)
                   
                    
                    
                }
            }
        }
        }
    }


#Preview {
    MyCardView(card: .constant(CardProfile(cardTitle: "")))
}
