---
layout: "post"
title: "Chapter 12 Touch Events and UIResponder Part2"
date: "2014-07-07T14:18:48+09:00"
lang: "en"
permalink: "/blog/2014/07/07/chapter-12-touch-events-and-uiresponder-part2/"
---

## Handling multiple touches

SwiftBNRDrawView.swift

```swift
import UIKit

class SwiftBNRDrawView: UIView {
    var linesInProgress: Dictionary<NSValue, SwiftBNRLine> = Dictionary()
    var finishedLines: Array<SwiftBNRLine> = SwiftBNRLine[]()

    init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = UIColor.grayColor()
        self.multipleTouchEnabled = true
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

        UIColor.redColor().set()
        for line in self.linesInProgress.values {
            strokeLine(line)
        }
    }

    override func touchesBegan(touches: NSSet!, withEvent event: UIEvent!) {
        println("DrawView: touchesBegan")

        for t in touches.allObjects as UITouch[] {
            var location: CGPoint = t.locationInView(self)

            var line = SwiftBNRLine()
            line.begin = location
            line.end = location

            var key = NSValue(nonretainedObject: t)
            self.linesInProgress[key] = line
        }

        self.setNeedsDisplay()
    }

    override func touchesMoved(touches: NSSet!, withEvent event: UIEvent!) {
        println("DrawView: touchesMoved")

        for t in touches.allObjects as UITouch[] {
            var key = NSValue(nonretainedObject: t)
            var line = self.linesInProgress[key]

            line!.end = t.locationInView(self)
        }

        self.setNeedsDisplay()
    }

    override func touchesEnded(touches: NSSet!, withEvent event: UIEvent!) {
        println("DrawView: touchesEnded")

        for t in touches.allObjects as UITouch[] {
            var key = NSValue(nonretainedObject: t)
            var line = self.linesInProgress[key]

            self.finishedLines.append(line!)
            self.linesInProgress.removeValueForKey(key)
        }

        self.setNeedsDisplay()
    }
}
```
