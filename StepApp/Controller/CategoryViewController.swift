//
//  CategoryViewController.swift
//  StepApp
//
//  Created by AhmadALshafei on 9/9/25.
//

import UIKit
import RealmSwift

class CategoryViewController: UITableViewController {
    
    let realm = try! Realm()
    var categoryArray: Results<Category>?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Categories"
        loadCategories()
    }
    
    // MARK: - TableView DataSource
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return categoryArray?.count ?? 1
    }
    
    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "categoryCell", for: indexPath)
        let category = categoryArray?[indexPath.row]
        cell.textLabel?.text = category?.title ?? "No Category Added yet"
        cell.accessoryType = category?.itemStatuse ?? false ? .checkmark : .none
        return cell
    }
    
    // MARK: - TableView Delegate
    override func tableView(_ tableView: UITableView,
                            didSelectRowAt indexPath: IndexPath) {
        // الانتقال لشاشة العناصر
        let itemsVC = storyboard?.instantiateViewController(identifier: "ViewController") as! ViewController
        itemsVC.selectedCategory = categoryArray?[indexPath.row]
        navigationController?.pushViewController(itemsVC, animated: true)
    }
    
    // دعم النقل بين الصفوف
    override func tableView(_ tableView: UITableView,
                            canMoveRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    override func tableView(_ tableView: UITableView,
                            moveRowAt sourceIndexPath: IndexPath,
                            to destinationIndexPath: IndexPath) {
        // تحديث قيمة order بدل swapAt
        try! realm.write {
            let movedCategory = categoryArray?[sourceIndexPath.row]
            movedCategory?.order = destinationIndexPath.row
        }
        loadCategories()
    }
    
    // MARK: - Swipe Actions (حذف + مفضلة)
    override func tableView(_ tableView: UITableView,
                            trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {
        
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { _, _, completionHandler in
            let categoryToDelete = self.categoryArray?[indexPath.row]
            try! self.realm.write {
                self.realm.delete(categoryToDelete!.items) // حذف العناصر المرتبطة
                self.realm.delete(categoryToDelete!)
            }
            tableView.deleteRows(at: [indexPath], with: .automatic)
            completionHandler(true)
        }
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
    
    override func tableView(_ tableView: UITableView,
                            leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {
        
        let favoriteAction = UIContextualAction(style: .normal, title: "Favorite") { _, _, completionHandler in
            try! self.realm.write {
                self.categoryArray?[indexPath.row].itemStatuse.toggle()
            }
            tableView.reloadRows(at: [indexPath], with: .automatic)
            completionHandler(true)
        }
        favoriteAction.backgroundColor = .systemGreen
        return UISwipeActionsConfiguration(actions: [favoriteAction])
    }
    
    // MARK: - Add Category
    @IBAction func addCategory(_ sender: UIBarButtonItem) {
        let alert = UIAlertController(title: "Add Category", message: "Enter category name", preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Category name" }
        
        let action = UIAlertAction(title: "Add", style: .default) { _ in
            if let textField = alert.textFields?.first, let newCategoryText = textField.text, !newCategoryText.isEmpty {
                let newCategory = Category()
                newCategory.title = newCategoryText
                newCategory.order = (self.categoryArray?.count ?? 0) // ترتيب مبدئي
                self.save(category: newCategory)
            }
        }
        
        alert.addAction(action)
        present(alert, animated: true)
    }
    
    // MARK: - Realm Handling
    func save(category: Category) {
        try! realm.write {
            realm.add(category)
        }
        tableView.reloadData()
    }
    
    func  loadCategories() {
        categoryArray = realm.objects(Category.self)
        tableView.reloadData()
    }
}
