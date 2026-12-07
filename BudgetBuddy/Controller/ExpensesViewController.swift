//
//  ExpensesViewController.swift
//  BudgetBuddy


import UIKit

class ExpensesViewController: UIViewController,
    UITableViewDataSource, UITableViewDelegate,
    UIPickerViewDataSource, UIPickerViewDelegate {

    let manager = BudgetManager.shared
    let tableView = UITableView()

    let categories = [
        "Food",
        "Transportation",
        "Shopping",
        "Entertainment",
        "Bills",
        "Education",
        "Other"
    ]

    let categoryPicker = UIPickerView()
    let datePicker = UIDatePicker()

    weak var categoryField: UITextField?
    weak var dateField: UITextField?

    let dateFormatter = DateFormatter()

    override func viewDidLoad() {
        super.viewDidLoad()
         
        navigationItem.title = "Expenses"
        
        view.backgroundColor = .systemBackground

        dateFormatter.dateStyle = .medium

        categoryPicker.dataSource = self
        categoryPicker.delegate = self

        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels

        datePicker.addTarget(
            self,
            action: #selector(dateChanged),
            for: .valueChanged
        )

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addExpense)
        )

        tableView.frame = view.bounds
        tableView.autoresizingMask = [
            .flexibleWidth,
            .flexibleHeight
        ]

        tableView.dataSource = self
        tableView.delegate = self

        view.addSubview(tableView)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    @objc func addExpense() {
        showExpenseForm(existing: nil)
    }

    func showExpenseForm(existing: Expense?) {

        let alert = UIAlertController(
            title: existing == nil ? "Add Expense" : "Edit Expense",
            message: "Enter expense information",
            preferredStyle: .alert
        )

        // Expense name
        alert.addTextField {
            $0.placeholder = "Expense Name"
            $0.text = existing?.name
        }

        // Expense amount
        alert.addTextField {
            $0.placeholder = "Amount ($)"
            $0.keyboardType = .decimalPad

            if let existing = existing {
                $0.text = String(existing.amount)
            }
        }

        // Category picker
        alert.addTextField {
            $0.placeholder = "Select Category"
            $0.text = existing?.category ?? self.categories[0]
            $0.inputView = self.categoryPicker
            $0.inputAccessoryView = self.makeToolbar()

            self.categoryField = $0
        }

        let selectedRow = categories.firstIndex(
            of: existing?.category ?? categories[0]
        ) ?? 0

        categoryPicker.selectRow(
            selectedRow,
            inComponent: 0,
            animated: false
        )

        // Date picker
        datePicker.date = existing?.date ?? Date()

        alert.addTextField {
            $0.placeholder = "Select Date"
            $0.text = self.dateFormatter.string(
                from: self.datePicker.date
            )

            $0.inputView = self.datePicker
            $0.inputAccessoryView = self.makeToolbar()

            self.dateField = $0
        }

        alert.addAction(UIAlertAction(
            title: "Cancel",
            style: .cancel
        ))

        alert.addAction(UIAlertAction(
            title: "Save",
            style: .default
        ) { _ in

            let name = alert.textFields?[0].text?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

            let amountText = alert.textFields?[1].text ?? ""

            let category = self.categories[
                self.categoryPicker.selectedRow(inComponent: 0)
            ]

            guard !name.isEmpty,
                  let amount = Double(amountText),
                  amount.isFinite,
                  amount > 0 else {

                self.showError()
                return
            }

            let expense = Expense(
                id: existing?.id ?? UUID(),
                name: name,
                amount: amount,
                category: category,
                date: self.datePicker.date
            )

            if existing == nil {
                self.manager.addExpense(expense)
            } else {
                self.manager.updateExpense(expense)
            }

            self.tableView.reloadData()
        })

        present(alert, animated: true)
    }

    // MARK: - Category Picker

    func numberOfComponents(
        in pickerView: UIPickerView
    ) -> Int {
        return 1
    }

    func pickerView(
        _ pickerView: UIPickerView,
        numberOfRowsInComponent component: Int
    ) -> Int {
        return categories.count
    }

    func pickerView(
        _ pickerView: UIPickerView,
        titleForRow row: Int,
        forComponent component: Int
    ) -> String? {
        return categories[row]
    }

    func pickerView(
        _ pickerView: UIPickerView,
        didSelectRow row: Int,
        inComponent component: Int
    ) {
        categoryField?.text = categories[row]
    }

    // MARK: - Date Picker

    @objc func dateChanged() {
        dateField?.text = dateFormatter.string(
            from: datePicker.date
        )
    }

    // MARK: - Keyboard Toolbar

    func makeToolbar() -> UIToolbar {

        let toolbar = UIToolbar()
        toolbar.sizeToFit()

        let space = UIBarButtonItem(
            barButtonSystemItem: .flexibleSpace,
            target: nil,
            action: nil
        )

        let done = UIBarButtonItem(
            barButtonSystemItem: .done,
            target: self,
            action: #selector(dismissPicker)
        )

        toolbar.items = [space, done]

        return toolbar
    }

    @objc func dismissPicker() {
        presentedViewController?.view.endEditing(true)
    }

    // MARK: - Validation

    func showError() {

        let alert = UIAlertController(
            title: "Invalid Input",
            message: "Enter a valid name and positive amount.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(
            title: "OK",
            style: .default
        ))

        present(alert, animated: true)
    }

    // MARK: - Table View

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        return manager.expenses.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = UITableViewCell(
            style: .subtitle,
            reuseIdentifier: nil
        )

        let expense = manager.expenses[indexPath.row]

        let amount = String(
            format: "$%.2f",
            expense.amount
        )

        let date = dateFormatter.string(
            from: expense.date
        )

        cell.textLabel?.text = "\(expense.name) - \(amount)"

        cell.detailTextLabel?.text =
            "\(expense.category) • \(date)"

        cell.accessoryType = .disclosureIndicator

        return cell
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        tableView.deselectRow(
            at: indexPath,
            animated: true
        )

        showExpenseForm(
            existing: manager.expenses[indexPath.row]
        )
    }

    func tableView(
        _ tableView: UITableView,
        commit editingStyle: UITableViewCell.EditingStyle,
        forRowAt indexPath: IndexPath
    ) {

        if editingStyle == .delete {

            manager.deleteExpense(at: indexPath.row)

            tableView.deleteRows(
                at: [indexPath],
                with: .automatic
            )
        }
    }
}
