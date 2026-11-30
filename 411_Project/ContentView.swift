import SwiftUI
import Playgrounds

struct ContentView: View {
    @State private var message = "Here is the app!"

    var body: some View {
        NavigationStack{
            VStack(spacing: 20) {
                Text(message)
                    .font(.title)
                    .padding()
                
                NavigationLink(destination: FactsView()) {
                    Label("Cat facts!", systemImage: "cat.fill")
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.blue)
                .foregroundStyle(.white)
                .cornerRadius(10)
                
                NavigationLink(destination: CatMatchingGame()) {
                    Label("Cat Matching Game", systemImage: "gamecontroller.fill")
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.green)
                .foregroundStyle(.white)
                .cornerRadius(10)
                
                NavigationLink(destination:AxolotlView()) {
                    Label("Axolotl Facts!", systemImage: "pawprint.fill")
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.orange)
                .foregroundStyle(.white)
                .cornerRadius(10)
                
                NavigationLink(destination: AxolotlGame()) {
                    Label("Axolotl Quiz/Game!", systemImage: "gamecontroller.fill")
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.pink)
                .foregroundStyle(.white)
                .cornerRadius(10)
            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
}

#Playground {
    _ = 1 + 2
}
