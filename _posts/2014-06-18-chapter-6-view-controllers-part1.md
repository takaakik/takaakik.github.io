---
layout: "post"
title: "Chapter 6 View Controllers Part1"
date: "2014-06-18T19:07:20+09:00"
lang: "en"
permalink: "/blog/2014/06/18/chapter-6-view-controllers-part1/"
---

## Setting the root view controller

SwiftBNRHypnosisViewController.swift

```swift
import UIKit

class SwiftBNRHypnosisViewController: UIViewController {
    override func loadView() {
        var frame: CGRect = UIScreen.mainScreen().bounds
        var backgroundView: SwiftBNRHypnosisView = SwiftBNRHypnosisView(frame: frame)

        self.view = backgroundView;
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

        var hvc: SwiftBNRHypnosisViewController = SwiftBNRHypnosisViewController()
        self.window!.rootViewController = hvc

        self.window!.backgroundColor = UIColor.whiteColor()
        self.window!.makeKeyAndVisible()
        return true
    }
```
