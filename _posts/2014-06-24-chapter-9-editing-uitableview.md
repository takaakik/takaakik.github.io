---
layout: "post"
title: "Chapter 9 Editing UITableView"
date: "2014-06-24T18:34:12+09:00"
lang: "en"
permalink: "/blog/2014/06/24/chapter-9-editing-uitableview/"
---

SwiftBNRItemViewController.swift

```swift
import UIKit

class SwiftBNRItemViewController: UITableViewController, UITableViewDataSource, UITableViewDelegate  {

    // http://forums.bignerdranch.com/viewtopic.php?f=489&t=8939

    // All instances of TableViewController should use UITableViewStyle.Plain
    // and this initializer
    convenience init() {
        self.init(style: UITableViewStyle.Plain)
    }

    /*
    // should be using this, but use of UITableViewController.init(style:) has a
    // bug where it accidentally calls "unimplemented initializer 'init(nibName:bundle:)"
    init() {
        super.init(style: UITableViewStyle.Plain)
    }
    */

    override func viewDidLoad() {
        super.viewDidLoad()
        self.tableView.registerClass(UITableViewCell.self, forCellReuseIdentifier: "UITableViewCell")
        self.tableView.tableHeaderView = self.headerView
    }

    override func tableView(tableView: UITableView!, numberOfRowsInSection section: Int) -> Int {
        return SwiftBNRItemStore.sharedStore.allItems.count
    }

    override func tableView(tableView: UITableView!, cellForRowAtIndexPath indexPath:NSIndexPath!) -> UITableViewCell! {
        //let cell = UITableViewCell(style: UITableViewCellStyle.Default, reuseIdentifier: "UITableViewCell")
        let cell : UITableViewCell = tableView.dequeueReusableCellWithIdentifier("UITableViewCell", forIndexPath: indexPath) as UITableViewCell
        var items = SwiftBNRItemStore.sharedStore.allItems
        var item = SwiftBNRItem()
        item = items[indexPath.row]

        cell.textLabel.text = item.description

        return cell
    }

    override func tableView(tableView: UITableView!, commitEditingStyle editingStyle:UITableViewCellEditingStyle, forRowAtIndexPath indexPath:NSIndexPath) {
        if (editingStyle == UITableViewCellEditingStyle.Delete) {
            var items = SwiftBNRItemStore.sharedStore.allItems
            var item = SwiftBNRItem()
            item = items[indexPath.row]

            SwiftBNRItemStore.sharedStore.removeItem(item)

            self.tableView.deleteRowsAtIndexPaths([indexPath], withRowAnimation: UITableViewRowAnimation.Fade)
        }
    }

    override func tableView(tableView: UITableView!, moveRowAtIndexPath sourceIndexPath:NSIndexPath, toIndexPath destinationIndexPath:NSIndexPath) {
        SwiftBNRItemStore.sharedStore.moveItemAtIndex(sourceIndexPath.row, toIndex: destinationIndexPath.row)
    }

    var _headerView : UIView? = nil
    @IBOutlet var headerView : UIView {
        get {
            if !_headerView {
                NSBundle.mainBundle().loadNibNamed("HeaderView", owner: self, options: nil)
            }
            return _headerView!
        }
        set {
            _headerView = newValue
        }
    }

    @IBAction func addNewItem(sender: AnyObject) {
        var newItem = SwiftBNRItemStore.sharedStore.createItem()

        let lastRow = SwiftBNRItemStore.sharedStore.allItems.indexOf(object: newItem)
        let indexPath = NSIndexPath(forRow: lastRow, inSection:0)

        self.tableView.insertRowsAtIndexPaths([indexPath], withRowAnimation: UITableViewRowAnimation.Top);
    }

    @IBAction func toggleEditingMode(sender: AnyObject) {
        if (self.editing) {
            sender.setTitle("Edit", forState: UIControlState.Normal)
            self.setEditing(false, animated:true)
        } else {
            sender.setTitle("Done", forState: UIControlState.Normal)
            self.setEditing(true, animated:true)
        }
    }
}
```

SwiftBNRItemStore.swift

```swift
import UIKit

// http://forums.bignerdranch.com/viewtopic.php?f=490&t=8942

import Foundation
extension Array {
    func indexOf(#object:AnyObject) -> Int {
        return self.bridgeToObjectiveC().indexOfObject(object)
    }
}

let _GlobalItemStoreSharedInstance = SwiftBNRItemStore()

class SwiftBNRItemStore: NSObject {

    class var sharedStore : SwiftBNRItemStore {
        return _GlobalItemStoreSharedInstance
    }

    var _privateItems = SwiftBNRItem[]()

    var allItems: SwiftBNRItem[] {
        return _privateItems
    }

    func createItem() -> SwiftBNRItem {
        var item = SwiftBNRItem.randomItem()
        _privateItems.append(item)
        return item
    }

    func removeItem(item: SwiftBNRItem) {
        for (index, element) in enumerate(_privateItems) {
            if element === item {
                _privateItems.removeAtIndex(index)
            }
        }
    }

    func moveItemAtIndex(fromIndex: Int, toIndex: Int) {
        if (fromIndex == toIndex) {
            return
        }

        let item = _privateItems[fromIndex]

        _privateItems.removeAtIndex(fromIndex)
        _privateItems.insert(item, atIndex: toIndex)
    }
}
```
