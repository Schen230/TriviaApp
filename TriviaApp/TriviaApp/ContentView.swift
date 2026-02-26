// TriviaApp/TriviaApp/ContentView.swift
//
//  ContentView.swift
//  TriviaApp
//
//  Created by Sunny Chen on 10/28/24.
//

import SwiftUI

struct ContentView: View {
    @State private var numberOfQuestions: String = "10"
    @State private var selectedCategory: String = "Any Category"
    @State private var difficulty: String = "medium"
    @State private var selectedType: String = "multiple"
    @State private var selectedTimerDuration: String = "30 seconds"

    @State private var categories: [String] = []
    @State private var types = ["Any Type", "Multiple Choice", "True/False"]
    let timerDurations = ["30 seconds", "60 seconds", "120 seconds", "300 seconds", "1 hour"]

    @State private var questions: [Question] = []
    @State private var showQuestions: Bool = false

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Trivia Game")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding()

                TextField("Number of Questions", text: $numberOfQuestions)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()

                HStack {
                    Text("Select Category:")
                        .font(.headline)
                    Spacer()
                    Picker("Select Category", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .frame(width: 175)
                }
                .padding()

                Picker("Select Difficulty", selection: $difficulty) {
                    Text("Easy").tag("easy")
                    Text("Medium").tag("medium")
                    Text("Hard").tag("hard")
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()

                HStack {
                    Text("Select Type:")
                        .font(.headline)
                    Spacer()
                    Picker("Select Type", selection: $selectedType) {
                        Text("Multiple Choice").tag("multiple")
                        Text("True/False").tag("boolean")
                    }
                    .pickerStyle(MenuPickerStyle())
                    .frame(width: 150)
                }
                .padding()

                HStack {
                    Text("Timer Duration:")
                        .font(.headline)
                    Spacer()
                    Picker("Timer Duration", selection: $selectedTimerDuration) {
                        ForEach(timerDurations, id: \.self) { duration in
                            Text(duration).tag(duration)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .frame(width: 150)
                }
                .padding()

                NavigationLink(
                    destination: QuestionsView(
                        questions: questions,
                        timerDuration: parseDuration(selectedTimerDuration)
                    )
                ) {
                    Text("Start Trivia")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding()
                .simultaneousGesture(TapGesture().onEnded(fetchQuestions))
            }
            .padding()
            .onAppear(perform: loadCategories)
        }
    }

    private func parseDuration(_ duration: String) -> Int {
        switch duration {
        case "30 seconds": return 30
        case "60 seconds": return 60
        case "120 seconds": return 120
        case "300 seconds": return 300
        case "1 hour": return 3600
        default: return 30
        }
    }

    private func loadCategories() {
        let url = URL(string: "https://opentdb.com/api_category.php")!
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil else {
                print("Error fetching categories: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            do {
                let json = try JSONDecoder().decode(CategoryResponse.self, from: data)
                DispatchQueue.main.async {
                    self.categories = json.trivia_categories.map { $0.name }
                    if !self.categories.isEmpty {
                        self.selectedCategory = self.categories[0]
                    }
                }
            } catch {
                print("Error decoding JSON: \(error.localizedDescription)")
            }
        }
        task.resume()
    }

    private func fetchQuestions() {
        // Clear any previous questions to avoid showing stale data
        self.questions = []

        let categoryID = selectedCategory == "Any Category" ? "" : "\(categories.firstIndex(of: selectedCategory)! + 9)"
        let urlString = "https://opentdb.com/api.php?amount=\(numberOfQuestions)&category=\(categoryID)&difficulty=\(difficulty)&type=\(selectedType)"
        
        guard let url = URL(string: urlString) else { return }

        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil else {
                print("Error fetching questions: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            do {
                let json = try JSONDecoder().decode(QuestionsResponse.self, from: data)
                DispatchQueue.main.async {
                    // Decode all questions and store them in the questions array
                    self.questions = json.results.map { question in
                        Question(
                            category: question.category,
                            type: question.type,
                            difficulty: question.difficulty,
                            question: decodeHtmlEntities(question.question),
                            correct_answer: decodeHtmlEntities(question.correct_answer),
                            incorrect_answers: question.incorrect_answers.map { decodeHtmlEntities($0) }
                        )
                    }
                    self.showQuestions = true
                }
            } catch {
                print("Error decoding JSON: \(error.localizedDescription)")
            }
        }
        task.resume()
    }


    // HTML Decoding Function
    private func decodeHtmlEntities(_ text: String) -> String {
        guard let data = text.data(using: .utf8) else { return text }

        let options: [NSAttributedString.DocumentReadingOptionKey: Any] = [
            .documentType: NSAttributedString.DocumentType.html,
            .characterEncoding: String.Encoding.utf8.rawValue
        ]

        do {
            let attributedString = try NSAttributedString(data: data, options: options, documentAttributes: nil)
            return attributedString.string
        } catch {
            print("Error decoding HTML: \(error.localizedDescription)")
            return text
        }
    }
}

struct CategoryResponse: Codable {
    let trivia_categories: [Category]
}

struct Category: Codable {
    let id: Int
    let name: String
}

struct QuestionsResponse: Codable {
    let response_code: Int
    let results: [Question]
}

struct Question: Codable {
    let category: String
    let type: String
    let difficulty: String
    let question: String
    let correct_answer: String
    let incorrect_answers: [String]
}

#Preview {
    ContentView()
}
