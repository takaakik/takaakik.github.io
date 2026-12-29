---
layout: "post"
title: "Chapter 7 Delegation and Text Input Part1"
date: "2014-06-20T18:34:09+09:00"
lang: "en"
permalink: "/blog/2014/06/20/chapter-7-delegation-and-text-input-part1/"
---

## Adding the Labels to the Screen

## Motion Effects

SwiftBNRHypnosisViewController.swift

```swift
import UIKit

class SwiftBNRHypnosisViewController: UIViewController, UITextFieldDelegate {

-- snip --

    func textFieldShouldReturn(textField: UITextField!) -> Bool {
        println("\(textField.text)")

        self.drawHypnoticMessage(textField.text)

        textField.text = ""
        textField.resignFirstResponder()

        return true
    }

    func drawHypnoticMessage(message: NSString) {
        for (var i = 0; i < 20; i++) {

            var messageLabel = UILabel()

            messageLabel.backgroundColor = UIColor.clearColor()
            messageLabel.textColor = UIColor.whiteColor();
            messageLabel.text = message;

            messageLabel.sizeToFit();

            var width = UInt32(self.view.bounds.size.width - messageLabel.bounds.size.width);
            var x = Int(arc4random() % width)

            var height = UInt32(self.view.bounds.size.height - messageLabel.bounds.size.height);
            var y = Int(arc4random() % height)

            var frame = messageLabel.frame
            frame.origin = CGPointMake(CGFloat(x), CGFloat(y))
            messageLabel.frame = frame;

            self.view.addSubview(messageLabel)

            var motionEffect = UIInterpolatingMotionEffect(keyPath: "center.x", type: UIInterpolatingMotionEffectType.TiltAlongHorizontalAxis)
            motionEffect.minimumRelativeValue = -25;
            motionEffect.maximumRelativeValue = 25;
            messageLabel.addMotionEffect(motionEffect);

            motionEffect = UIInterpolatingMotionEffect(keyPath: "center.y", type: UIInterpolatingMotionEffectType.TiltAlongVerticalAxis)
            motionEffect.minimumRelativeValue = -25;
            motionEffect.maximumRelativeValue = 25;
            messageLabel.addMotionEffect(motionEffect);
        }
    }
}
```
