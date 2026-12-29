---
layout: "post"
title: "Chapter 13 UIGestureRecognizer and UIMenuController Part3"
date: "2014-07-11T18:26:56+09:00"
lang: "en"
permalink: "/blog/2014/07/11/chapter-13-uigesturerecognizer-and-uimenucontroller-part3/"
---

## UIMenuController

SwiftBNRDrawView.swift

```swift
import UIKit

extension Array {
    func indexOfObject(object : AnyObject) -> NSInteger
    {
        return (self as NSArray).indexOfObject(object)
    }

    mutating func removeObject(object : AnyObject)
    {
        let index = self.indexOfObject(object)
        if (index != NSNotFound) {
            self.removeAtIndex(index)
        }
    }
}

class SwiftBNRDrawView: UIView {

-- snip --

    func tap(gr: UIGestureRecognizer) {
        println("Recognized tap")

        let point = gr.locationInView(self)
        self.selectedLine = lineAtPoint(point)

        if (self.selectedLine) {
            println("selectedLine found")

            self.becomeFirstResponder()

            let menu = UIMenuController.sharedMenuController()

            let deleteItem = UIMenuItem(title: "Delete", action: "deleteLine:")
            menu.menuItems = [deleteItem]

            menu.setTargetRect(CGRectMake(point.x, point.y, 2, 2), inView: self)
            menu.setMenuVisible(true, animated: true)
        } else {
            println("selectedLine not found")

            UIMenuController.sharedMenuController().setMenuVisible(false, animated: true)
        }

        self.setNeedsDisplay()
    }

    override func canBecomeFirstResponder() -> Bool {
        return true
    }

    func deleteLine(sender: AnyObject) {
        println("deleteLine")

        self.finishedLines.removeObject(self.selectedLine!)
        self.selectedLine = nil

        self.setNeedsDisplay()
    }
}
```

extension Array part is from
[Swift: ObjC-like Array index](http://ericasadun.com/2014/06/05/swift-objc-like-array-index/)
