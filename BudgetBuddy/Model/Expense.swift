//  Expense.swift
//  BudgetBuddy


import Foundation

struct Expense: Codable, Identifiable {
    var id = UUID()
    var name: String
    var amount: Double
    var category: String
    var date: Date
}
