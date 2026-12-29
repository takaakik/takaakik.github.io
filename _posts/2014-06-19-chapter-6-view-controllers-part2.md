---
layout: "post"
title: "Chapter 6 View Controllers Part2"
date: "2014-06-19T15:53:41+09:00"
lang: "en"
permalink: "/blog/2014/06/19/chapter-6-view-controllers-part2/"
---

## Another UIViewController

SwiftBNRReminderViewController.swift

```swift
import UIKit

class SwiftBNRReminderViewController: UIViewController {
    @IBOutlet var datePicker: UIDatePicker

    @IBAction func addReminder(AnyObject) {
        var date: NSDate = self.datePicker.date;
        println("Setting a reminder for \(date)");
    }
}
```

AppDelegate.swif

```swift
import UIKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?


    func application(application: UIApplication, didFinishLaunchingWithOptions launchOptions: NSDictionary?) -> Bool {
        self.window = UIWindow(frame: UIScreen.mainScreen().bounds)
        // Override point for customization after application launch.

        let hvc = SwiftBNRHypnosisViewController()

        var appBundle: NSBundle = NSBundle.mainBundle()

        let rvc = SwiftBNRReminderViewController(nibName: "SwiftBNRReminderViewController", bundle: appBundle)

        self.window!.rootViewController = rvc

        self.window!.backgroundColor = UIColor.whiteColor()
        self.window!.makeKeyAndVisible()
        return true
    }
```

When setting SwiftBNRReminderViewController.xib’s file owner, if SwiftBNRReminderViewController does not appear on the select box, you need to choose something with a strange prefix like _TtC14SwiftHypnoNerd30SwiftBNRReminderViewController.
