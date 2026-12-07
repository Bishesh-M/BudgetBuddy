//
//  ViewController.swift
//  BudgetBuddy
//
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet weak var budgetLabel: UILabel!
    @IBOutlet weak var spentLabel: UILabel!
    @IBOutlet weak var remainingLabel: UILabel!
    @IBOutlet weak var budgetProgressBar: UIProgressView!
    @IBOutlet weak var statusLabel: UILabel!

    let manager = BudgetManager.shared

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Home"
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateDashboard()
    }

    func updateDashboard() {

        budgetLabel.text = String(
            format: "$%.2f", manager.budget)

        spentLabel.text = String(
            format: "$%.2f", manager.totalSpent)

        remainingLabel.text = String(
            format: "$%.2f", manager.remaining)

        if manager.budget > 0 {
            budgetProgressBar.progress = Float(
                manager.totalSpent / manager.budget)
        } else {
            budgetProgressBar.progress = 0
        }

        if manager.remaining < 0 {
            statusLabel.text = "Budget Exceeded!"
            statusLabel.textColor = .systemRed
            budgetProgressBar.progressTintColor = .systemRed
        } else {
            statusLabel.text = "Within Budget"
            statusLabel.textColor = .systemGreen
            budgetProgressBar.progressTintColor = .systemGreen
        }
    }
}
