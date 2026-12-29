---
layout: "post"
title: "Chapter 13 UIGestureRecognizer and UIMenuController Part5"
date: "2014-07-15T16:21:33+09:00"
lang: "en"
permalink: "/blog/2014/07/15/chapter-13-uigesturerecognizer-and-uimenucontroller-part5/"
---

## UIPanGestureRecognizer and Simultaneous Recognizers

SwiftBNRDrawView.swift

```swift
class SwiftBNRDrawView: UIView, UIGestureRecognizerDelegate {
    var moveRecognizer: UIPanGestureRecognizer = UIPanGestureRecognizer()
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

        self.moveRecognizer = UIPanGestureRecognizer(target: self, action: "moveLine:")
        self.moveRecognizer.delegate = self;
        self.moveRecognizer.cancelsTouchesInView = false;
        self.addGestureRecognizer(self.moveRecognizer)
    }

    func gestureRecognizer(gestureRecognizer: UIGestureRecognizer!,
        shouldRecognizeSimultaneouslyWithGestureRecognizer otherGestureRecognizer: UIGestureRecognizer!) -> Bool {
        if (gestureRecognizer == self.moveRecognizer) {
            return true
        }
        return false
    }

-- snip --

    func moveLine(gr: UIPanGestureRecognizer) {
        if (!self.selectedLine) {
            return
        }

        if (gr.state == UIGestureRecognizerState.Changed) {
            let translation = gr.translationInView(self)

            var begin: CGPoint = self.selectedLine!.begin
            var end: CGPoint = self.selectedLine!.end
            begin.x += translation.x
            begin.y += translation.y
            end.x += translation.x
            end.y += translation.y

            self.selectedLine!.begin = begin
            self.selectedLine!.end = end

            self.setNeedsDisplay()

            gr.setTranslation(CGPointZero, inView: self)
        }
    }
}
```
