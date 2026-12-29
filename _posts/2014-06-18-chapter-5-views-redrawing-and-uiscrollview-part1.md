---
layout: "post"
title: "Chapter 5 Views: Redrawing and UIScrollView Part1"
date: "2014-06-18T17:07:11+09:00"
lang: "en"
permalink: "/blog/2014/06/18/chapter-5-views-redrawing-and-uiscrollview-part1/"
---

## The Run Loop and Redrawing Views

SwiftBNRHypnosisView.swift

```swift
class SwiftBNRHypnosisView: UIView {

    var circleColor : UIColor!

    init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = UIColor.clearColor()
        self.circleColor = UIColor.lightGrayColor()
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

        self.circleColor.setStroke()

        path.stroke()

        let logoImage = UIImage(named: "logo.png")
        logoImage.drawInRect(CGRectMake(center.x - (center.x/2),
                                        center.y - (center.y/2),
                                        center.x,
                                        center.y))

    }

    override func touchesBegan(touches: NSSet!, withEvent event: UIEvent!) {
        println("\(self.description) was touched")

        let red = Double(arc4random() % 100) / 100.0;
        let green = Double(arc4random() % 100) / 100.0;
        let blue = Double(arc4random() % 100) / 100.0;

        var randomColor: UIColor = UIColor(red: CGFloat(red), green: CGFloat(green), blue: CGFloat(blue), alpha: CGFloat(1.0))

        self.circleColor = randomColor;
        self.setNeedsDisplay();
    }
}
```
