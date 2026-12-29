---
layout: "post"
title: "Chapter 13 UIGestureRecognizer and UIMenuController Part4"
date: "2014-07-15T13:26:59+09:00"
lang: "en"
permalink: "/blog/2014/07/15/chapter-13-uigesturerecognizer-and-uimenucontroller-part4/"
---

## UILongPressGestureRecognizer

SwiftBNRDrawView.swift

```swift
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

        let pressRecognizer = UILongPressGestureRecognizer(target:self, action: "longPress:")
        self.addGestureRecognizer(pressRecognizer)
    }

-- snip --

    func longPress(gr: UIGestureRecognizer) {
        if (gr.state == UIGestureRecognizerState.Began) {
            let point = gr.locationInView(self)
            self.selectedLine = lineAtPoint(point)

            if (self.selectedLine) {
                self.linesInProgress = [:]
            }
        } else if (gr.state == UIGestureRecognizerState.Ended) {
            self.selectedLine = nil
        }
        self.setNeedsDisplay()
    }
}
```
