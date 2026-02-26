//
//  SummaryView.swift
//  TriviaApp
//
//  Created by Sunny Chen on 10/28/24.
//

import SwiftUI

struct SummaryView: View {
    let userAnswers: [UserAnswer]
    let score: Int
    @Environment(\.dismiss) var dismiss // Dismiss the view to go back to ContentView
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Quiz Summary")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding()
                
                Text("Score: \(score) / \(userAnswers.count)")
                    .font(.headline)
                    .padding(.bottom, 20)
                
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(userAnswers, id: \.question) { answer in
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Question: \(answer.question)")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                Text("Correct Answer: \(answer.correctAnswer)")
                                    .foregroundColor(.green)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                Text("Your Answer: \(answer.selectedAnswer ?? "No Answer")")
                                    .foregroundColor(
                                        answer.selectedAnswer == answer.correctAnswer ? .blue : .red
                                    )
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding()
                            .frame(maxWidth: .infinity, minHeight: 120) // Set consistent height for each block
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(10)
                        }
                    }
                    .padding()
                }
                
                Button(action: {
                    DispatchQueue.main.async {
                        dismiss() // Safely dismiss the view
                    }
                }) {
                    Text("Back")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding()
            }
            .navigationBarHidden(true) // Hide default navigation bar
        }
    }
}

