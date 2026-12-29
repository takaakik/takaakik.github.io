---
layout: "post"
title: "Chapter 6 View Controllers Part5"
date: "2014-06-20T13:29:16+09:00"
lang: "en"
permalink: "/blog/2014/06/20/chapter-6-view-controllers-part5/"
---

## Adding a Local Notification

SwiftBNRReminderViewController.swift

```swift
import UIKit

class SwiftBNRReminderViewController: UIViewController {

-- snip --

    @IBAction func addReminder(AnyObject) {
        var date: NSDate = self.datePicker.date;
        println("Setting a reminder for \(date)");

        var note = UILocalNotification();

        note.alertBody = "Hypnotise me!"
        note.fireDate = date
        UIApplication.sharedApplication().scheduleLocalNotification(note)
    }
}
```

AppDelegate.swift

```swift
import UIKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?


    func application(application: UIApplication, didFinishLaunchingWithOptions launchOptions: NSDictionary?) -> Bool {
        self.window = UIWindow(frame: UIScreen.mainScreen().bounds)
        // Override point for customization after application launch.
        application.registerUserNotificationSettings(UIUserNotificationSettings(forTypes: UIUserNotificationType.Sound | UIUserNotificationType.Alert |
            UIUserNotificationType.Badge, categories: nil
            ))
```
