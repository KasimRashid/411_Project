import SwiftUI

struct FactsResponse: Codable {
    let data: [CatFact]
    let last_page: Int
}
struct CatFact: Codable, Identifiable {
    let fact: String
    let length: Int
    var id: String { fact }

    enum CodingKeys: String, CodingKey {
        case fact, length
    }
}
struct FactsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var facts: [CatFact] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var currentPage = Int.random(in: 1...58)
    @State private var currentImage = "cat1"
    let catPics = ["cat1", "cat2", "cat3", "cat4", "cat5"]

    var body: some View {
        ZStack {
            // background
            Color(red: 0.88, green: 0.95, blue: 1.0)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                //Title
                Text("Cat Facts!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.blue)
                    .padding(.top, 16)
                //Cat pic
                Image(currentImage)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 180)
                    .cornerRadius(20)
                Spacer()
                //Facts
                if isLoading && facts.isEmpty {
                    ProgressView("Loading...").padding(.top, 20)
                } else if let errorMessage, facts.isEmpty {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(facts.prefix(2)) { item in
                            FactCard(fact: item.fact)
                        }
                    }
                    .padding(.horizontal, 4)
                }
                Spacer()
                Button {
                    Task {
                        await fetchFacts()
                    }
                } label: {
                    Label("Get More", systemImage: "arrow.clockwise")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.blue)
                        .cornerRadius(15)
                }
                .disabled(isLoading)

                Button {
                    dismiss()
                } label: {
                    Label("Home", systemImage: "house.fill")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.purple)
                        .cornerRadius(15)
                }
            }
            .padding()
        }
        .task {
            await fetchFacts()
        }
    }

    func fetchFacts() async {
        isLoading = true
        errorMessage = nil
        guard
            let url = URL(
                string: "https://catfact.ninja/facts?max_length=120&limit=4&page=\(currentPage)"
        ) else {
            isLoading = false
            return
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(
                FactsResponse.self,
                from: data
            )
            var seen = Set<String>()
            let uniqueNewFacts = decoded.data.filter { item in
                let cleaned = item.fact
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .lowercased()
                return !cleaned.isEmpty && seen.insert(cleaned).inserted
            }

            // Replace the current facts
            facts = Array(uniqueNewFacts.shuffled().prefix(3))

            // Rotate cat pics
            let otherImages = catPics.filter { $0 != currentImage }
            if let nextImage = otherImages.randomElement() {
                currentImage = nextImage
            }
            currentPage = currentPage < decoded.last_page
                ? currentPage + 1
                : 1

        } catch {
            errorMessage = "Couldn't load facts. Try again."
        }
        isLoading = false
    }
    struct FactCard: View {
        let fact: String

        var body: some View {
            Text(fact)
                .font(.body)
                .foregroundStyle(.black)
                .lineSpacing(5)
                .multilineTextAlignment(.center)
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(.white)
                .cornerRadius(20)
                .shadow(color: .blue.opacity(0.25), radius: 5)
        }
    }
}

#Preview {
    NavigationStack {
        FactsView()
    }
}
