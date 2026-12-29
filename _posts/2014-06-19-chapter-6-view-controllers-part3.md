---
layout: "post"
title: "Chapter 6 View Controllers Part3"
date: "2014-06-19T17:23:09+09:00"
lang: "en"
permalink: "/blog/2014/06/19/chapter-6-view-controllers-part3/"
---

## TabBarController

AppDelegate.swift

```swift
import UIKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?


    func application(application: UIApplication, didFinishLaunchingWithOptions launchOptions: NSDictionary?) -> Bool {
        self.window = UIWindow(frame: UIScreen.mainScreen().bounds)
        // Override point for customization after application launch.
        var appBundle: NSBundle = NSBundle.mainBundle()

        let hvc = SwiftBNRHypnosisViewController(nibName: "SwiftBNRHypnosisViewController", bundle: appBundle)
        let rvc = SwiftBNRReminderViewController(nibName: "SwiftBNRReminderViewController", bundle: appBundle)

        let tabBarController = UITabBarController();
        tabBarController.viewControllers = [hvc, rvc]

        self.window!.rootViewController = tabBarController

        self.window!.backgroundColor = UIColor.whiteColor()
        self.window!.makeKeyAndVisible()
        return true
    }
```

SwiftBNRHypnosisViewController.swift

```swift
import UIKit

class SwiftBNRHypnosisViewController: UIViewController {

    init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: NSBundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        // Custom initialization
        self.tabBarItem.title = "Hypnotise";

        let image = UIImage(named: "Hypno.png");
        self.tabBarItem.image = image;
    }
```

SwiftBNRReminderViewController.swift

```swift
import UIKit

class SwiftBNRReminderViewController: UIViewController {

    init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: NSBundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        // Custom initialization
        self.tabBarItem.title = "Reminder";

        let image = UIImage(named: "Hypno.png");
        self.tabBarItem.image = image;
    }
```
