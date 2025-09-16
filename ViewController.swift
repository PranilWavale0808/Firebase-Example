//
//  ViewController.swift
//  pranilFirebase
//
//  Created by Pratiksha Anil Wavale on 01/09/25.
//

import UIKit
import FirebaseDatabase

class ViewController: UIViewController {

    @IBOutlet weak var todoTableView: UITableView!
    var todoArray: [[String: String]] = [[:]]
    override func viewDidLoad() {
        super.viewDidLoad()
        
        Database.database().reference().child("Todos").observe(.value) { snapshot in
            let snaps = snapshot.children
            self.todoArray = []
            for snap in snaps {
                let value = (snap as! DataSnapshot).value
                self.todoArray.append(value as! [String : String])
            }
            
            DispatchQueue.main.async {
                self.todoTableView.reloadData()
            }
            
        }
    }


    @IBAction func navigateToAddTodoVC(_ sender: UIBarButtonItem) {
        let VC = storyboard?.instantiateViewController(withIdentifier: "AddTodoViewController") as! AddTodoViewController
        navigationController?.pushViewController(VC, animated: true)
    }
}

extension ViewController: UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return todoArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell")
        cell?.textLabel?.text = todoArray[indexPath.row]["title"]
        return cell!
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let obj = todoArray[indexPath.row]
        let editAction = UIContextualAction(style: .normal, title: "Edit") { (act, view, nil) in
            let alertAC = UIAlertController(title: "Edit title", message: "", preferredStyle: .alert)
            
            alertAC.addTextField()
            alertAC.textFields![0].text = obj["title"]
            let okAction = UIAlertAction(title:"Ok", style: .default) { act in
                Database.database().reference().child("Todos").child(obj["id"]!).updateChildValues(["title": alertAC.textFields![0].text ?? ""])
            }
            
            let cancelaction = UIAlertAction(title: "Cancel", style: .destructive)
            
            alertAC.addAction(okAction)
            alertAC.addAction(cancelaction)
            self.present(alertAC, animated: true)
        }
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { (act, view, nil) in
            Database.database().reference().child("Todos").child(obj["id"]!).removeValue()
        }
        return UISwipeActionsConfiguration(actions: [editAction, deleteAction])
    }
}

