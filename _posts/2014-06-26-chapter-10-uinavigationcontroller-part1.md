---
layout: "post"
title: "Chapter 10 UINavigationController Part1"
date: "2014-06-26T18:47:20+09:00"
lang: "en"
permalink: "/blog/2014/06/26/chapter-10-uinavigationcontroller-part1/"
---

## Additional UIViewController

SwiftBNRItemViewController.swift

```swift
import UIKit

class SwiftBNRItemViewController: UITableViewController, UITableViewDataSource, UITableViewDelegate  {

-- snip --

    override func tableView(tableView: UITableView!, didSelectRowAtIndexPath indexPath: NSIndexPath!) {
        var detailViewController = SwiftBNRDetailViewController(nibName: "SwiftBNRDetailViewController", bundle: nil)

        var items = SwiftBNRItemStore.sharedStore.allItems
        var selectedItem = items[indexPath.row]

        detailViewController.item = selectedItem

        self.navigationController.pushViewController(detailViewController, animated: true)
    }

    override func viewWillAppear(animated: Bool) {
        super.viewWillAppear(animated)

        self.tableView.reloadData()
    }
```

SwiftBNRDetailViewController.swift

```swift
import UIKit

class SwiftBNRDetailViewController: UIViewController {

    @IBOutlet var nameField : UITextField
    @IBOutlet var serialNumberField : UITextField
    @IBOutlet var valueField : UITextField
    @IBOutlet var dateLabel : UILabel

    var item : SwiftBNRItem = SwiftBNRItem()

    init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: NSBundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        // Custom initialization
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }

    override func viewWillAppear(animated: Bool) {
        super.viewWillAppear(animated);

        self.nameField.text = item.itemName
        self.serialNumberField.text = item.serialNumber
        self.valueField.text = "\(item.valueInDollars)"

        let dateFormatter = NSDateFormatter()
        dateFormatter.dateStyle = .MediumStyle
        dateFormatter.timeStyle = .NoStyle
        self.dateLabel.text = "\(dateFormatter.stringFromDate(item.createDate))"
    }

    override func viewWillDisappear(animated: Bool) {
        super.viewWillDisappear(animated)

        self.view.endEditing(true)

        item.itemName = self.nameField.text
        item.serialNumber = self.serialNumberField.text
        item.valueInDollars = self.valueField.text.toInt()!
    }
}
```
