//
//  BudgetViewController.swift
//  BudgetBuddy
//

import UIKit

class BudgetViewController: UIViewController {

    let manager = BudgetManager.shared

    let budgetField = UITextField()
    let saveButton = UIButton(type: .system)
    let remainingLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Budget"
        view.backgroundColor = .systemGroupedBackground

        // Wallet icon
        let walletIcon = UIImageView(
            image: UIImage(systemName: "wallet.pass.fill")
        )
        walletIcon.tintColor = .systemGreen
        walletIcon.contentMode = .scaleAspectFit
        walletIcon.heightAnchor.constraint(
            equalToConstant: 65
        ).isActive = true

        // Heading
        let heading = UILabel()
        heading.text = "Manage Your Budget"
        heading.font = .boldSystemFont(ofSize: 26)
        heading.textColor = .systemGreen
        heading.textAlignment = .center

        let subtitle = UILabel()
        subtitle.text = "Set your spending limit"
        subtitle.textColor = .secondaryLabel
        subtitle.textAlignment = .center

        // Budget input
        let budgetTitle = UILabel()
        budgetTitle.text = "Total Budget ($)"
        budgetTitle.font = .boldSystemFont(ofSize: 18)

        budgetField.placeholder = "Enter your budget"
        budgetField.keyboardType = .decimalPad
        budgetField.borderStyle = .roundedRect
        budgetField.font = .systemFont(ofSize: 22)
        budgetField.heightAnchor.constraint(
            equalToConstant: 50
        ).isActive = true

        // Save button
        saveButton.setTitle("Save Budget", for: .normal)
        saveButton.backgroundColor = .systemGreen
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        saveButton.layer.cornerRadius = 12

        saveButton.heightAnchor.constraint(
            equalToConstant: 50
        ).isActive = true

        saveButton.addTarget(
            self,
            action: #selector(saveBudget),
            for: .touchUpInside
        )

        // Budget card
        let budgetCard = UIStackView(
            arrangedSubviews: [
                budgetTitle,
                budgetField,
                saveButton
            ]
        )

        budgetCard.axis = .vertical
        budgetCard.spacing = 16
        budgetCard.backgroundColor = .secondarySystemGroupedBackground
        budgetCard.layer.cornerRadius = 16
        budgetCard.isLayoutMarginsRelativeArrangement = true
        budgetCard.layoutMargins = UIEdgeInsets(
            top: 20, left: 20,
            bottom: 20, right: 20
        )

        // Remaining balance card
        let remainingTitle = UILabel()
        remainingTitle.text = "Remaining Balance"
        remainingTitle.textColor = .white
        remainingTitle.font = .systemFont(ofSize: 18)

        remainingLabel.textColor = .white
        remainingLabel.font = .boldSystemFont(ofSize: 36)

        let balanceCard = UIStackView(
            arrangedSubviews: [
                remainingTitle,
                remainingLabel
            ]
        )

        balanceCard.axis = .vertical
        balanceCard.spacing = 12
        balanceCard.backgroundColor = .systemGreen
        balanceCard.layer.cornerRadius = 16
        balanceCard.isLayoutMarginsRelativeArrangement = true
        balanceCard.layoutMargins = UIEdgeInsets(
            top: 25, left: 20,
            bottom: 25, right: 20
        )

        // Footer
        let footer = UILabel()
        footer.text = "Plan wisely. Spend responsibly."
        footer.textColor = .secondaryLabel
        footer.font = .systemFont(ofSize: 14)
        footer.textAlignment = .center

        // Main layout
        let stack = UIStackView(
            arrangedSubviews: [
                walletIcon,
                heading,
                subtitle,
                budgetCard,
                balanceCard,
                footer
            ]
        )

        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false

        // Scroll view for portrait and landscape
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = true
        scrollView.keyboardDismissMode = .onDrag

        view.addSubview(scrollView)
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([

            scrollView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor
            ),

            scrollView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor
            ),

            scrollView.leadingAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.leadingAnchor
            ),

            scrollView.trailingAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.trailingAnchor
            ),

            stack.topAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.topAnchor,
                constant: 25
            ),

            stack.bottomAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.bottomAnchor,
                constant: -25
            ),

            stack.leadingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.leadingAnchor,
                constant: 25
            ),

            stack.trailingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.trailingAnchor,
                constant: -25
            ),

            stack.widthAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.widthAnchor,
                constant: -50
            )
        ])
        
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        budgetField.text = String(format: "%.2f", manager.budget)
        updateBalance()
    }

    func updateBalance() {
        remainingLabel.text = String(
            format: "$%.2f", manager.remaining
        )
    }

    @objc func saveBudget() {

        guard let text = budgetField.text,
              let amount = Double(text),
              amount.isFinite,
              amount >= 0 else {

            let alert = UIAlertController(
                title: "Invalid Budget",
                message: "Enter a valid budget amount.",
                preferredStyle: .alert
            )

            alert.addAction(
                UIAlertAction(title: "OK", style: .default)
            )

            present(alert, animated: true)
            return
        }

        manager.setBudget(amount)
        updateBalance()
        view.endEditing(true)
    }
}
