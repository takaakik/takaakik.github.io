---
layout: "post"
title: "Chapter 6 View Controllers Part6"
date: "2014-06-20T13:54:56+09:00"
lang: "en"
permalink: "/blog/2014/06/20/chapter-6-view-controllers-part6/"
---

## Loaded and Appearing Views

SwiftBNRReminderViewController.swift

```swift
import UIKit

class SwiftBNRReminderViewController: UIViewController {

-- snip --

    override func viewDidLoad(){
        super.viewDidLoad()

        println("SwiftBNRReminderViewController loaded its view.")
    }

    override func viewWillAppear(animated: Bool) {
        super.viewWillAppear(animated);

        self.datePicker.minimumDate = NSDate(timeIntervalSinceNow: 60)
    }
}
```

SwiftBNRHypnosisViewController.swift

```swift
import UIKit

class SwiftBNRHypnosisViewController: UIViewController {

-- snip --

    override func viewDidLoad(){
        super.viewDidLoad()

        println("SwiftBNRHypnosisViewController loaded its view.")
    }
}
```
