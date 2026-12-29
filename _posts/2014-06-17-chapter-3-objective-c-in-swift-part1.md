---
layout: "post"
title: "Chapter 3: Objective-C in Swift Part1"
date: "2014-06-17T13:28:03+09:00"
lang: "en"
permalink: "/blog/2014/06/17/chapter-3-objective-c-in-swift-part1/"
---

## Strong and Weak References

```swift
SwiftBNRItem.swift
class SwiftBNRItem: NSObject {
-- snip --
    var containedItem: SwiftBNRItem?
    weak var container: SwiftBNRItem?

-- snip --

    // Designated initializer for SwiftBNRItem
    init(name: String = "Item", value: Integer = 0, sNumber: String = "")
    {
        itemName = name
        serialNumber = sNumber
        valueInDollars = value
        createDate = NSDate.date()
        containedItem = nil
        container = nil

        super.init()
    }


-- snip -
    deinit
    {
        println("Destroyed: \(self.description)")
    }
```

main.swift

```swift
var backpack: SwiftBNRItem?
backpack = SwiftBNRItem(name: "Backpack")
items.append(backpack!);

var calculator: SwiftBNRItem?
calculator = SwiftBNRItem(name: "Calculator");
items.append(calculator!);

backpack!.containedItem = calculator;
calculator!.container = backpack;

backpack = nil
calculator = nil

for item in items {
    println("\(item.description)")
}

println("Setting items to nil...")
items.removeAll()
```

if you did not put “weak” keyword, the out put would be like

```text
Backpack () : Worth $0, recorded on 2014-06-17 04:25:39 +0000
Calculator () : Worth $0, recorded on 2014-06-17 04:25:39 +0000
Setting items to nil...
Program ended with exit code: 0
```

otherwise

```text
Backpack () : Worth $0, recorded on 2014-06-17 04:33:39 +0000
Calculator () : Worth $0, recorded on 2014-06-17 04:33:39 +0000
Setting items to nil...
Destroyed: Backpack () : Worth $0, recorded on 2014-06-17 04:33:39 +0000
Destroyed: Calculator () : Worth $0, recorded on 2014-06-17 04:33:39 +0000
Program ended with exit code: 0
```
