---
layout: "post"
title: "Chapter 10 UINavigationController Part2"
date: "2014-06-27T17:44:35+09:00"
lang: "en"
permalink: "/blog/2014/06/27/chapter-10-uinavigationcontroller-part2/"
---

## UINavigationBar

SwiftBNRItemViewController.swift

```swift
import UIKit

class SwiftBNRItemViewController: UITableViewController, UITableViewDataSource, UITableViewDelegate  {

    // http://forums.bignerdranch.com/viewtopic.php?f=489&t=8939

    // All instances of TableViewController should use UITableViewStyle.Plain
    // and this initializer
    convenience init() {
        self.init(style: UITableViewStyle.Plain)

        let navItem = self.navigationItem;
        navItem.title = "Homepwner";

        let bbi = UIBarButtonItem(barButtonSystemItem: UIBarButtonSystemItem.Add, target: self, action: "addNewItem:")
        navItem.rightBarButtonItem = bbi;

        navItem.leftBarButtonItem = self.editButtonItem();
    }

    /*
    // should be using this, but use of UITableViewController.init(style:) has a
    // bug where it accidentally calls "unimplemented initializer 'init(nibName:bundle:)"
    init() {
        super.init(style: UITableViewStyle.Plain)
    }
    */
```

SwiftBNRDetailViewController.swift

```swift
import UIKit

class SwiftBNRDetailViewController: UIViewController {

-- snip --

    override func viewWillAppear(animated: Bool) {
        super.viewWillAppear(animated);

        self.navigationItem.title = item.itemName

        self.nameField.text = item.itemName
        self.serialNumberField.text = item.serialNumber
        self.valueField.text = "\(item.valueInDollars)"

        let dateFormatter = NSDateFormatter()
        dateFormatter.dateStyle = .MediumStyle
        dateFormatter.timeStyle = .NoStyle
        self.dateLabel.text = "\(dateFormatter.stringFromDate(item.createDate))"
    }
```
