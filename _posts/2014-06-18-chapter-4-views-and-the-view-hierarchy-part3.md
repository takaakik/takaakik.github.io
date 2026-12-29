---
layout: "post"
title: "Chapter 4: Views and the View Hierarchy Part3"
date: "2014-06-18T16:41:44+09:00"
lang: "en"
permalink: "/blog/2014/06/18/chapter-4-views-and-the-view-hierarchy-part3/"
---

## Bronze Challenge: Draw an Image

SwiftBNRHypnosisView.swift

```swift
class SwiftBNRHypnosisView: UIView {

-- snip --

    override func drawRect(rect: CGRect)
    {

-- snip --

        path.stroke()

        let logoImage = UIImage(named: "logo.png")
        logoImage.drawInRect(CGRectMake(center.x - (center.x/2),
                                        center.y - (center.y/2),
                                        center.x,
                                        center.y))

    }

}
```
