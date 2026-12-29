---
layout: "post"
title: "Chapter 4: Views and the View Hierarchy Part2"
date: "2014-06-18T12:43:52+09:00"
lang: "en"
permalink: "/blog/2014/06/18/chapter-4-views-and-the-view-hierarchy-part2/"
---

## Drawing concentric circles

SwiftBNRHypnosisView.swift

```swift
import UIKit

class SwiftBNRHypnosisView: UIView {

    init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = UIColor.clearColor()
    }

    // Only override drawRect: if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func drawRect(rect: CGRect)
    {
        let bounds: CGRect = self.bounds
        var center = CGPoint()
        center.x = bounds.origin.x + bounds.size.width / 2.0
        center.y = bounds.origin.y + bounds.size.height / 2.0

        let maxRadius = CGFloat(hypot(Double(bounds.size.width), Double(bounds.size.height)) / 2.0)
        var path: UIBezierPath = UIBezierPath()

        for (var currentRadius = maxRadius; currentRadius > 0; currentRadius -= 20) {
            path.moveToPoint(CGPointMake(center.x + currentRadius, center.y))

            path.addArcWithCenter(center,
                radius: currentRadius,
                startAngle: 0.0,
                endAngle: Float(M_PI) * 2.0,
                clockwise: true)
        }

        path.lineWidth = 10

        UIColor.lightGrayColor().setStroke()

        path.stroke()
    }

}
```

the difficult part was

```swift
let maxRadius = CGFloat(hypot(Double(bounds.size.width), Double(bounds.size.height)) / 2.0)
```

if you do like

```swift
let maxRadius = hypot(bounds.size.width, bounds.size.height) / 2.0
```

it gives you an error

```text
'NSNumber' is not a subtype of 'CDouble'
```

I did explicit type cast, with some help from this forum [Chapter 5 in Swift (including previous challenges)](http://forums.bignerdranch.com/viewtopic.php?f=486&t=8927&p=25283#p25283)
