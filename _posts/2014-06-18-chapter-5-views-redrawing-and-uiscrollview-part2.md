---
layout: "post"
title: "Chapter 5 Views: Redrawing and UIScrollView Part2"
date: "2014-06-18T17:33:37+09:00"
lang: "en"
permalink: "/blog/2014/06/18/chapter-5-views-redrawing-and-uiscrollview-part2/"
---

## Using UIScrollView

AppDelegate.swift

```swift
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?


    func application(application: UIApplication, didFinishLaunchingWithOptions launchOptions: NSDictionary?) -> Bool {
        self.window = UIWindow(frame: UIScreen.mainScreen().bounds)

        var screenRect: CGRect = self.window!.bounds
        var bigRect: CGRect = screenRect;
        bigRect.size.width *= 2.0;
        bigRect.size.height *= 2.0;

        var scrollView: UIScrollView = UIScrollView(frame: screenRect)
        self.window!.addSubview(scrollView)

        var hynosisView: SwiftBNRHypnosisView = SwiftBNRHypnosisView(frame: bigRect)
        scrollView.addSubview(hynosisView)

        scrollView.contentSize = bigRect.size;

        self.window!.backgroundColor = UIColor.whiteColor()
        self.window!.makeKeyAndVisible()
        return true
    }
```
