---
layout: "post"
title: "Chapter 13 UIGestureRecognizer and UIMenuController Part2"
date: "2014-07-10T13:58:14+09:00"
lang: "en"
permalink: "/blog/2014/07/10/chapter-13-uigesturerecognizer-and-uimenucontroller-part2/"
---

## Multiple Gesture Recognizers

SwiftBNRDrawView.swift

```swift
import UIKit

class SwiftBNRDrawView: UIView {
    var linesInProgress: Dictionary<NSValue, SwiftBNRLine> = Dictionary()
    var finishedLines: Array<SwiftBNRLine> = SwiftBNRLine[]()
    weak var selectedLine: SwiftBNRLine?

    init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = UIColor.grayColor()
        self.multipleTouchEnabled = true

        let doubleTapRecognizer = UITapGestureRecognizer(target: self, action: "doubleTap:")
        doubleTapRecognizer.numberOfTapsRequired = 2
        doubleTapRecognizer.delaysTouchesBegan = true
        self.addGestureRecognizer(doubleTapRecognizer)

        let tapRecognizer = UITapGestureRecognizer(target: self, action: "tap:")
        tapRecognizer.delaysTouchesBegan = true
        tapRecognizer.requireGestureRecognizerToFail(doubleTapRecognizer)
        self.addGestureRecognizer(tapRecognizer)

    }

-- snip --

    override func drawRect(rect: CGRect) {
        UIColor.blackColor().set()
        for line in self.finishedLines {
            strokeLine(line)
        }

        UIColor.redColor().set()
        for line in self.linesInProgress.values {
            strokeLine(line)
        }

        if self.selectedLine {
            UIColor.greenColor().set()
            strokeLine(selectedLine!)
        }
    }

-- snip --

    func doubleTap(gr: UIGestureRecognizer) {
        println("Recognized Double Tap")

        self.linesInProgress = [:]
        self.finishedLines = []

        // however set to weak ref, selectedLine does not disappear without a line below...
        self.selectedLine = nil

        self.setNeedsDisplay()
    }

    func tap(gr: UIGestureRecognizer) {
        println("Recognized tap")

        let point = gr.locationInView(self)
        self.selectedLine = lineAtPoint(point)

        self.setNeedsDisplay()
    }

    func lineAtPoint(p: CGPoint) -> SwiftBNRLine? {
        for l in self.finishedLines {
            var start = l.begin;
            var end = l.end;

            for (var t = 0.0; t <= 1.0; t += 0.05) {
                var x = Double(start.x) + Double(t) * (Double(end.x) - Double(start.x))
                var y = Double(start.y) + Double(t) * (Double(end.y) - Double(start.y))

                if (hypot(x - Double(p.x), y - Double(p.y)) < 20.0) {
                    return l
                }
            }
        }
        return nil
    }
}
```
