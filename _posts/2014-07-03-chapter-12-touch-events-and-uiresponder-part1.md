---
layout: "post"
title: "Chapter 12 Touch Events and UIResponder Part1"
date: "2014-07-03T18:38:47+09:00"
lang: "en"
permalink: "/blog/2014/07/03/chapter-12-touch-events-and-uiresponder-part1/"
---

## Turning Touches into Lines

SwiftBNRLine.swift

```swift
import UIKit

class SwiftBNRLine: NSObject {
    var begin: CGPoint = CGPoint()
    var end: CGPoint = CGPoint()
}
```

SwiftBNRDrawView.swift

```swift
import UIKit

class SwiftBNRDrawView: UIView {
    var currentLine: SwiftBNRLine?
    var finishedLines: Array<SwiftBNRLine> = SwiftBNRLine[]()

    init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = UIColor.grayColor()
    }

    func strokeLine(line: SwiftBNRLine) {
        var bp = UIBezierPath()
        bp.lineWidth  = 10
        bp.lineCapStyle = kCGLineCapRound

        bp.moveToPoint(line.begin)
        bp.addLineToPoint(line.end)
        bp.stroke()
    }

    override func drawRect(rect: CGRect) {
        UIColor.blackColor().set()
        for line in self.finishedLines {
            strokeLine(line)
        }

        if self.currentLine {
            UIColor.redColor().set()
            strokeLine(self.currentLine!)
        }
    }

    override func touchesBegan(touches: NSSet!, withEvent event: UIEvent!) {
        var t = touches.anyObject() as UITouch
        var location: CGPoint = t.locationInView(self)

        if !self.currentLine {
            self.currentLine = SwiftBNRLine()
        }

        self.currentLine!.begin = location
        self.currentLine!.end = location

        self.setNeedsDisplay()
    }

    override func touchesMoved(touches: NSSet!, withEvent event: UIEvent!) {
        var t = touches.anyObject() as UITouch
        var location: CGPoint = t.locationInView(self)

        self.currentLine!.end = location

        self.setNeedsDisplay()
    }

    override func touchesEnded(touches: NSSet!, withEvent event: UIEvent!) {
        self.finishedLines.append(self.currentLine!)

        self.currentLine = nil

        self.setNeedsDisplay()
    }
}
```

SwiftBNRDrawViewController.swift

```swift
import UIKit

class SwiftBNRDrawViewController: UIViewController {

    override func loadView() {
        self.view = SwiftBNRDrawView(frame: CGRectZero)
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

        let dvc = SwiftBNRDrawViewController()
        self.window!.rootViewController = dvc

        self.window!.backgroundColor = UIColor.whiteColor()
        self.window!.makeKeyAndVisible()
        return true
    }
}
```
