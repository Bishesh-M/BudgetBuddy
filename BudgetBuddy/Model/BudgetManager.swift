//  BudgetManager.swift
//  BudgetBuddy


import Foundation

class BudgetManager {

    static let shared = BudgetManager()

    var expenses: [Expense] = []
    var budget: Double = 500

    let categories = [
        "Food",
        "Transportation",
        "Shopping",
        "Entertainment",
        "Bills",
        "Other"
    ]

    private init() {
        loadData()
    }

    // Calculate total expenses
    var totalSpent: Double {
        return expenses.reduce(0) { $0 + $1.amount }
    }

    // Calculate remaining budget
    var remaining: Double {
        return budget - totalSpent
    }

    // Add an expense
    func addExpense(_ expense: Expense) {
        expenses.append(expense)
        saveData()
    }

    // Delete an expense
    func deleteExpense(at index: Int) {
        expenses.remove(at: index)
        saveData()
    }

    // Update an expense
    func updateExpense(_ expense: Expense) {
        if let index = expenses.firstIndex(
            where: { $0.id == expense.id }
        ) {
            expenses[index] = expense
            saveData()
        }
    }

    // Update the budget
    func setBudget(_ amount: Double) {
        budget = amount
        saveData()
    }

    // Calculate spending by category
    func categoryTotal(_ category: String) -> Double {
        return expenses
            .filter { $0.category == category }
            .reduce(0) { $0 + $1.amount }
    }

    // Save data using UserDefaults
    func saveData() {
        if let data = try? JSONEncoder().encode(expenses) {
            UserDefaults.standard.set(data, forKey: "expenses")
        }

        UserDefaults.standard.set(budget, forKey: "budget")
    }

    // Load saved data
    func loadData() {
        if let data = UserDefaults.standard.data(forKey: "expenses"),
           let savedExpenses = try? JSONDecoder().decode(
               [Expense].self, from: data
           ) {
            expenses = savedExpenses
        }

        if UserDefaults.standard.object(forKey: "budget") != nil {
            budget = UserDefaults.standard.double(forKey: "budget")
        }
    }
}
