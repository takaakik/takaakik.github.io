---
layout: "post"
title: "Chapter 8 UITableView and UITableViewController"
date: "2014-06-24T13:14:59+09:00"
lang: "en"
permalink: "/blog/2014/06/24/chapter-8-uitableview-and-uitableviewcontroller/"
---

AppDelegate.swift

```swift
import UIKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?


    func application(application: UIApplication, didFinishLaunchingWithOptions launchOptions: NSDictionary?) -> Bool {
        self.window = UIWindow(frame: UIScreen.mainScreen().bounds)
        // Override point for customization after application launch.

        let itemViewController = SwiftBNRItemViewController()
        self.window!.rootViewController = itemViewController

        self.window!.backgroundColor = UIColor.whiteColor()
        self.window!.makeKeyAndVisible()
        return true
    }
```

SwiftBNRItemViewController.swift

```swift
import UIKit

class SwiftBNRItemViewController: UITableViewController, UITableViewDataSource, UITableViewDelegate  {

    // http://forums.bignerdranch.com/viewtopic.php?f=489&t=8939

    // All instances of TableViewController should use UITableViewStyle.Plain
    // and this initializer
    convenience init() {
        self.init(style: UITableViewStyle.Plain)

        // Initialize the ItemStore to have 5 random items
        for _ in 0..5 {
            SwiftBNRItemStore.sharedStore.createItem()
        }
    }

    /*
    // should be using this, but use of UITableViewController.init(style:) has a
    // bug where it accidentally calls "unimplemented initializer 'init(nibName:bundle:)"
    init() {
        super.init(style: UITableViewStyle.Plain)
    }*/

    override func viewDidLoad() {
        super.viewDidLoad()
        self.tableView.registerClass(UITableViewCell.self, forCellReuseIdentifier: "UITableViewCell")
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
}
```

SwiftBNRItemStore.swift

```swift
import UIKit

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
}
```
