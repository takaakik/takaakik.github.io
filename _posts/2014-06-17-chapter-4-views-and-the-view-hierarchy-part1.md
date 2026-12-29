---
layout: "post"
title: "Chapter 4: Views and the View Hierarchy Part1"
date: "2014-06-17T17:23:06+09:00"
lang: "en"
permalink: "/blog/2014/06/17/chapter-4-views-and-the-view-hierarchy-part1/"
---

## Subclassing UIView

AppDelegate.swift

```swift
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?


    func application(application: UIApplication, didFinishLaunchingWithOptions launchOptions: NSDictionary?) -> Bool {
        self.window = UIWindow(frame: UIScreen.mainScreen().bounds)

        var firstFrame: CGRect  = CGRectMake(160, 240, 100, 150)
        var firstView: SwiftBNRHypnosisView = SwiftBNRHypnosisView(frame: firstFrame)
        firstView.backgroundColor = UIColor.redColor()

        self.window!.addSubview(firstView)

        var secondFrame: CGRect  = CGRectMake(20, 30, 50, 50)
        var secondView: SwiftBNRHypnosisView = SwiftBNRHypnosisView(frame: secondFrame)
        secondView.backgroundColor = UIColor.blueColor()

        //self.window!.addSubview(secondView)
        firstView.addSubview(secondView)

        self.window!.backgroundColor = UIColor.whiteColor()
        self.window!.makeKeyAndVisible()
        return true
    }
```
