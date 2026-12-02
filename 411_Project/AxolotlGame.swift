import SwiftUI

struct AxolotlQuestion {
    let question: String
    let options: [String]
    let answer: Int
}

struct AxolotlPhoto: Decodable {
    let image: String
}

struct AxolotlGame: View {
    @Environment(\.dismiss) private var dismiss
    @State private var current = 0
    @State private var score = 0
    @State private var picked: Int? = nil
    @State private var questions: [AxolotlQuestion] = []
    @State private var photos: [URL] = []
    @AppStorage("axolotlBestScore") private var bestScore = 0
    @AppStorage("axolotlGamesPlayed") private var gamesPlayed = 0

    let images = ["axolotl", "axolotl2", "axolotl3", "axolotl4", "axolotl5"]

    let allQuestions = [
        AxolotlQuestion(question: "Which lake are axolotls native to?",
                        options: ["Lake Xochimilco", "Lake Tahoe", "Lake Victoria"], answer: 0),
        AxolotlQuestion(question: "What can axolotls regenerate?",
                        options: ["Nothing", "Limbs, and parts of their heart and brain", "Only their tail"], answer: 1),
        AxolotlQuestion(question: "How many DNA base pairs are in the axolotl genome?",
                        options: ["3 million", "32 billion", "1 trillion"], answer: 1),
        AxolotlQuestion(question: "How do axolotls eat prey like worms?",
                        options: ["They chew it", "They use venom", "They use suction"], answer: 2),
        AxolotlQuestion(question: "How long do axolotls usually grow?",
                        options: ["8 to 12 inches", "1 to 2 inches", "3 feet"], answer: 0),
        AxolotlQuestion(question: "Which language does the name axolotl come from?",
                        options: ["Latin", "Nahuatl", "Greek"], answer: 1),
        AxolotlQuestion(question: "What colour are wild axolotls usually?",
                        options: ["Pink", "White", "Dark brown or black"], answer: 2),
        AxolotlQuestion(question: "What is the status of wild axolotls?",
                        options: ["Critically endangered", "Least concern", "Extinct"], answer: 0)
    ]

    var body: some View {
        ZStack {
            Color(red: 1.0, green: 0.92, blue: 0.95)
                .ignoresSafeArea()
            VStack(spacing: 15) {
                Text("Axolotl Quiz!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.pink)

                if questions.isEmpty {
                    ProgressView()
                } else if current >= questions.count {
                    Image(images[0])
                        .resizable()
                        .scaledToFit()
                        .frame(height: 180)
                        .cornerRadius(20)
                    Text("You got \(score) out of \(questions.count)!")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("Best score: \(bestScore)   Games played: \(gamesPlayed)")
                        .font(.subheadline)
                    Button("Play Again") {
                        startGame()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.pink)
                } else {
                    Text("Question \(current + 1) of \(questions.count)  Score: \(score)  Best: \(bestScore)")
                        .font(.subheadline)
                    if current < photos.count {
                        AsyncImage(url: photos[current]) { phase in
                            if let image = phase.image {
                                image
                                    .resizable()
                                    .scaledToFit()
                            } else {
                                Image(images[current % images.count])
                                    .resizable()
                                    .scaledToFit()
                            }
                        }
                        .frame(height: 180)
                        .cornerRadius(20)
                    } else {
                        Image(images[current % images.count])
                            .resizable()
                            .scaledToFit()
                            .frame(height: 180)
                            .cornerRadius(20)
                    }
                    Text(questions[current].question)
                        .font(.title3)
                        .multilineTextAlignment(.center)
                        .padding(15)
                        .frame(maxWidth: .infinity)
                        .background(.white)
                        .cornerRadius(20)

                    ForEach(0..<questions[current].options.count, id: \.self) { i in
                        Button {
                            pickAnswer(i)
                        } label: {
                            Text(questions[current].options[i])
                                .font(.headline)
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(buttonColor(i))
                                .cornerRadius(15)
                        }
                        .disabled(picked != nil)
                    }

                    if picked != nil {
                        Button("Next") {
                            picked = nil
                            current += 1
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.purple)
                    }
                }

                Spacer()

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
            }
            .padding()
        }
        .onAppear {
            if questions.isEmpty {
                startGame()
            }
        }
    }

    func buttonColor(_ i: Int) -> Color {
        guard let picked = picked else { return .pink }
        if i == questions[current].answer { return .green }
        if i == picked { return .red }
        return .gray
    }

    func pickAnswer(_ i: Int) {
        picked = i
        if i == questions[current].answer {
            score += 1
        }
        if current == questions.count - 1 {
            saveScore()
        }
    }

    func saveScore() {
        gamesPlayed += 1
        if score > bestScore {
            bestScore = score
        }
    }

    func loadPhotos() async {
        var found: [URL] = []
        for _ in 0..<questions.count {
            guard let url = URL(string: "https://theaxolotlapi.netlify.app/api/axolotls/random"),
                  let (data, _) = try? await URLSession.shared.data(from: url),
                  let photo = try? JSONDecoder().decode(AxolotlPhoto.self, from: data),
                  let imageURL = URL(string: photo.image) else { return }
            found.append(imageURL)
            photos = found
        }
    }

    func startGame() {
        questions = Array(allQuestions.shuffled().prefix(6))
        current = 0
        score = 0
        picked = nil
        photos = []
        Task { await loadPhotos() }
    }
}


#Preview {
    NavigationStack {
        AxolotlGame()
    }
}
