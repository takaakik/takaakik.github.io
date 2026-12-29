---
layout: "post"
title: "Chapter 2: Objective-C in Swift Part2"
date: "2014-06-13T17:31:30+09:00"
lang: "en"
permalink: "/blog/2014/06/13/chapter-2-objective-c-in-swift-part2/"
---

Creating an NSObject subclass and a instance method, the designated initializer. Overiding description part was difficult, refered to
[Overriding description method of NSObject from a Swift class](http://program.station.ez-net.jp/special/handbook/swift/class/description-override.asp)

BNRItem in Swift

```swift
import Cocoa

class SwiftBNRItem: NSObject {
    var itemName: String
    var serialNumber: String
    var valueInDollars: Integer
    var createDate: NSDate

    // Designated initializer for SwiftBNRItem
    init(name: String = "Item", value: Integer = 0, sNumber: String = "")
    {
        itemName = name
        serialNumber = sNumber
        valueInDollars = value
        createDate = NSDate.date()

        super.init()
    }

    override var description: String!
    {
        get
        {
            return "\(self.itemName) (\(self.serialNumber)) : Worth $\(self.valueInDollars), recorded on \(self.createDate)"
        }
    }
}
```
