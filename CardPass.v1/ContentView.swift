import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ProfileView()
                .tabItem {
                    Label("My Card", systemImage: "person.crop.circle.fill")
                }
            
            NavigationStack {
                MapView(title: "Nearby")
            }
            .tabItem {
                Label("Card Map", systemImage: "map.fill")
            }

            GoalsView()
                .tabItem {
                    Label("Goals", systemImage: "checklist")
                }

            CardCollectionView()
                .tabItem {
                    Label(" Collection", systemImage: "rectangle.stack.fill")
                }


            
        }
        .tint(Color.brandPrimary)
    }
}

/// Placeholder Home tab — replace with your real landing screen
/// (onboarding, featured people, recent cards, etc).


#Preview("Dark") {
    ContentView()
        //.preferredColorScheme(.dark)
}
