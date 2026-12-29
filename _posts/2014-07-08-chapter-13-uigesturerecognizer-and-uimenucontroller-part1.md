---
layout: "post"
title: "Chapter 13 UIGestureRecognizer and UIMenuController Part1"
date: "2014-07-08T13:26:28+09:00"
lang: "en"
permalink: "/blog/2014/07/08/chapter-13-uigesturerecognizer-and-uimenucontroller-part1/"
---

## Detecting Taps with UITapGestureRecognizer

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

        let doubleTapRecognizer = UITapGestureRecognizer(target: self, action: "doubleTap:");
        doubleTapRecognizer.numberOfTapsRequired = 2
        doubleTapRecognizer.delaysTouchesBegan = true

        self.addGestureRecognizer(doubleTapRecognizer)
    }

-- snip --

    func doubleTap(gestureRecognizer: UIGestureRecognizer) {
        println("Recognized Double Tap")

        self.linesInProgress = [:]
        self.finishedLines = []

        self.setNeedsDisplay()
    }
}
```
