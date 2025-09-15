//
//  ViewController.swift
//  StepApp
//
//  Created by AhmadALshafei on 8/31/25.
//

import UIKit
import RealmSwift

class ViewController: UITableViewController {
    
    @IBOutlet var tableview: UITableView!
    @IBOutlet weak var addButton: UIBarButtonItem!
    @IBOutlet weak var search: UISearchBar!
    
    let realm = try! Realm()
    var selectedCategory: Category? {
        didSet {
            loadItem()
        }
    }
    var array: Results<Item>?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = selectedCategory?.title ?? "Items"
        
        // تهيئة بيانات العناصر
        if let category = selectedCategory {
            array = category.items
        }
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
        
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - TableView DataSource
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return array?.count ?? 1
    }
    
    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ItemCell", for: indexPath)
        if let item = array?[indexPath.row] {
            cell.textLabel?.text = item.title
            cell.accessoryType = item.itemStatuse ? .checkmark : .none
        } else {
            cell.textLabel?.text = "No Item Added yet"
        }
        return cell
    }
    
    // MARK: - TableView Delegate
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let item = array?[indexPath.row] {
            try! realm.write {
                // toggle() : Use this method to toggle a Boolean value from true to false or from false to true
                item.itemStatuse.toggle()
            }
            tableView.reloadRows(at: [indexPath], with: .automatic)
        }
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    override func tableView(_ tableView: UITableView,
                            canMoveRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    override func tableView(_ tableView: UITableView,
                            moveRowAt sourceIndexPath: IndexPath,
                            to destinationIndexPath: IndexPath) {
        guard let items = array else { return }
        try! realm.write {
            let movedItem = items[sourceIndexPath.row]  // ناخد نسخة
            items.remove(at: sourceIndexPath.row)       // نحذف النسخة الأصلية
            items.insert(movedItem, at: destinationIndexPath.row) // نضيف النسخة
        }
    }
    
    // Swipe Actions - Delete
    override func tableView(_ tableView: UITableView,
                            trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { _, _, completionHandler in
            if let itemToDelete = self.array?[indexPath.row] {
                try! self.realm.write {
                    self.realm.delete(itemToDelete)
                }
                tableView.deleteRows(at: [indexPath], with: .automatic)
            }
            completionHandler(true)
        }
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
    
    // Swipe Actions - Favorite
    override func tableView(_ tableView: UITableView,
                            leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {
        let favoriteAction = UIContextualAction(style: .normal, title: "Favorite") { _, _, completionHandler in
            print("Marked as favorite")
            completionHandler(true)
        }
        favoriteAction.backgroundColor = .systemGreen
        return UISwipeActionsConfiguration(actions: [favoriteAction])
    }
    
    // MARK: - Add Button
    @IBAction func addButton(_ sender: Any) {
        let alert = UIAlertController(title: "Add Item", message: "Enter item name", preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Task name" }
        
        let action = UIAlertAction(title: "Add", style: .default) { _ in
            if let textField = alert.textFields?.first,
               let newItemText = textField.text,
               !newItemText.isEmpty {
                
                if let currentCategory = self.selectedCategory {
                    try! self.realm.write {
                        let newItem = Item()
                        newItem.title = newItemText
                        newItem.time = Date()
                        currentCategory.items.append(newItem)
                    }
                    self.tableview.reloadData()
                }
            }
        }
        
        alert.addAction(action)
        present(alert, animated: true)
    }
    
    // MARK: - Data Handling
    func loadItem() {
        array = selectedCategory?.items
        tableView.reloadData()
    }
}

// MARK: - Search Bar Delegate
extension ViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        
        array = array?.filter("title CONTAINS[cd] %@", searchBar.text!).sorted(byKeyPath: "time", ascending: true)
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        let trimmedText = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedText.isEmpty {
            loadItem()
        } else {
            array = array?.filter("title CONTAINS[cd] %@", trimmedText)
                .sorted(byKeyPath: "time", ascending: true)
        }
        tableView.reloadData()
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        loadItem()
    }
}

