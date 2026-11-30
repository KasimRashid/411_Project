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
                    Text("Cat facts!")
                }
                .padding()
                .background(.blue)
                .foregroundStyle(.white)
                .cornerRadius(10)
                
                NavigationLink(destination: CatMatchingGame()) {
                    Text("Cat Matching Game")
                }
                .padding()
                .background(.green)
                .foregroundStyle(.white)
                .cornerRadius(10)
                
                NavigationLink(destination:AxolotlView()) {
                    Text("Axolotl Facts!")
                }
                .padding()
                .background(.orange)
                .foregroundStyle(.black)
                .cornerRadius(10)
                
                NavigationLink(destination: AxolotlGame()) {
                    Text("Axolotl Quiz/game!")
                }
                .padding()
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
