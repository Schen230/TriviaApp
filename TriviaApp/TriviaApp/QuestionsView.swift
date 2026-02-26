//
//  QuestionsView.swift
//  TriviaApp
//
//  Created by Sunny Chen on 10/28/24.
//

import SwiftUI

struct QuestionsView: View {
    var questions: [Question]
    var timerDuration: Int

    @State private var currentQuestionIndex: Int = 0
    @State private var selectedAnswer: String? = nil
    @State private var score: Int = 0
    @State private var showSummary: Bool = false
    @State private var userAnswers: [UserAnswer] = []
    @State private var shuffledAnswers: [String] = []
    @State private var remainingTime: Int = 0
    @State private var timer: Timer? = nil

    // New state to track if questions are loading
    @State private var isLoading: Bool = true

    var body: some View {
        VStack {
            if isLoading {
                // Show a loading indicator while questions are loading
                ProgressView("Loading questions...")
                    .padding()
                    .progressViewStyle(CircularProgressViewStyle())
            } else if questions.indices.contains(currentQuestionIndex) {
                // Show the question and answers when loaded
                Text(questions[currentQuestionIndex].question)
                    .padding()

                ForEach(shuffledAnswers, id: \.self) { answer in
                    Button(action: { selectedAnswer = answer }) {
                        Text(answer)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(selectedAnswer == answer ? Color.blue : Color.gray.opacity(0.2))
                            .foregroundColor(.black)
                            .cornerRadius(10)
                    }
                    .padding(5)
                }

                Text("Time Remaining: \(remainingTime) seconds")
                    .font(.headline)
                    .padding()

                Button(action: {
                    checkAnswer()
                    nextQuestion()
                }) {
                    Text("Next Question")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding()
                .onAppear {
                    if timer == nil {
                        startTimer()
                    }
                    shuffleAnswers()
                }
            } else {
                // Show this message if no questions are available after loading
                Text("No questions available.")
            }
        }
        .fullScreenCover(isPresented: $showSummary) {
            SummaryView(userAnswers: userAnswers, score: score)
        }
        .onAppear {
            // Simulate a short delay for loading questions
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isLoading = false // Set loading to false when questions are ready
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }

    private func startTimer() {
        remainingTime = timerDuration

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            DispatchQueue.main.async {
                if self.remainingTime > 0 {
                    self.remainingTime -= 1
                } else {
                    self.timer?.invalidate()
                    endQuiz()
                }
            }
        }
    }

    private func endQuiz() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
            if !showSummary { // Ensure the summary only shows once
                showSummary = true
            }
        }
    }

    private func nextQuestion() {
        saveUserAnswer()

        if currentQuestionIndex < questions.count - 1 {
            currentQuestionIndex += 1
            selectedAnswer = nil
            shuffleAnswers()
        } else {
            endQuiz()
        }
    }

    private func checkAnswer() {
        if selectedAnswer == questions[currentQuestionIndex].correct_answer {
            score += 1
        }
    }

    private func saveUserAnswer() {
        let question = questions[currentQuestionIndex]
        let userAnswer = UserAnswer(
            question: question.question,
            correctAnswer: question.correct_answer,
            selectedAnswer: selectedAnswer
        )
        userAnswers.append(userAnswer)
    }

    private func shuffleAnswers() {
        let question = questions[currentQuestionIndex]
        shuffledAnswers = (question.incorrect_answers + [question.correct_answer]).shuffled()
    }

    private func resetQuiz() {
        currentQuestionIndex = 0 // Resetting the question index
        userAnswers.removeAll() // Clearing previous answers
        shuffleAnswers() // Shuffle answers for the new quiz type
    }
}
