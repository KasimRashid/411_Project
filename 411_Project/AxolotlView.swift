import SwiftUI
struct AxolotlResponse: Codable{
    let extract: String
    let thumbnail: Thumbnail?
    struct Thumbnail: Codable{
        let source: String
    }
}
struct AxolotlView: View{
    @Environment(\.dismiss) private var dismiss
    @State private var facts: [String] = []
    @State private var currentFact = ""
    @State private var currentImage: String?
    @State private var isLoading = true
    @State private var errorMessage: String?
    let axolotlImages = ["axolotl", "axolotl2", "axolotl3", "axolotl4", "axolotl5"]
    var body: some View {
        ZStack {
            Color(red: 1.0, green: 0.92, blue: 0.95).ignoresSafeArea()
            VStack(spacing:20){
                Text("Axolotl Facts!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.pink)
                Text("Did you know?")
                    .font(.title2)
                    .fontWeight(.semibold)
                Image(currentImage ?? "axolotl")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 220)
                    .cornerRadius(20)
                if isLoading && facts.isEmpty {
                    ProgressView("Loading axolotl fact...").padding()
                } else if let errorMessage, facts.isEmpty {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                    Button("Try again") {
                        Task{
                            await loadFact()
                        }
                    }
                } else {
                    Text(currentFact)
                        .font(.title3)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.black)
                        .lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .background(.white)
                        .cornerRadius(20)
                        .shadow(color: .pink.opacity(0.3), radius: 5)
                }
                Button {
                    showAnotherFact()
                } label: {
                    Label("Another Fact!", systemImage: "arrow.clockwise")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.pink)
                        .cornerRadius(15)
                }
                .disabled(isLoading || facts.count < 2)
                Button {
                    dismiss()
                } label: {
                    Label("Home", systemImage: "house.fill")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.purple)
                        .cornerRadius(15)
                }
                Spacer()
                Link("information source: wikipedia", destination: URL(string: "https://en.wikipedia.org/wiki/Axolotl")!)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .task {
            await loadFact()
        }
    }
    func loadFact() async {
        guard let url = URL(string: "https://en.wikipedia.org/api/rest_v1/page/summary/Axolotl") else {
            errorMessage = "invalid API URL"
            isLoading = false
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            var request = URLRequest(url: url)
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            request.setValue("AnimalFactsApp/1.0 (animal)", forHTTPHeaderField: "User-Agent")
            let(data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else{
                throw URLError(.badServerResponse)
            }
            let decoded = try JSONDecoder().decode(AxolotlResponse.self, from: data)
            let newFacts = decoded.extract
                .components(separatedBy: ".")
                .map{$0.trimmingCharacters(in:.whitespacesAndNewlines)}
                .filter{!$0.isEmpty}
                .map{sentence in sentence.hasSuffix(".") ? sentence :sentence + "."}
            guard !newFacts.isEmpty else {
                throw URLError(.cannotDecodeContentData)
            }
            facts = newFacts
            currentFact = facts.randomElement() ?? facts[0]
            currentImage = axolotlImages.randomElement() ?? "axolotl"
        } catch {
            errorMessage = "failed to load facts. Try again."
            print("API Error:", error)
        }
        isLoading = false
    }
    func showAnotherFact() {
        guard facts.count > 1 else {return}
        var newFact = currentFact
        while newFact == currentFact {
            newFact = facts.randomElement() ?? currentFact
        }
        currentFact = newFact
        let otherImages = axolotlImages.filter {
            $0 != currentImage
        }
        currentImage = otherImages.randomElement() ?? "axolotl"
    }
}
#Preview {
    NavigationStack {
        AxolotlView()
    }
}
