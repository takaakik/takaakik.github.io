---
layout: "post"
title: "Chapter 2: Objective-C in Swift Part4"
date: "2014-06-13T17:56:38+09:00"
lang: "en"
permalink: "/blog/2014/06/13/chapter-2-objective-c-in-swift-part4/"
---

Implementing a class method. I think there is much better way to do this but it still works. As comments in the code say, `let` array does not really make it immutable, it’s the feature.

```swift
extension String {
    subscript (i: Int) -> String {
        return String(Array(self)[i])
    }
}

class SwiftBNRItem: NSObject {
-- snip --
    var newItem: SwiftBNRItem? = nil

    class func randomItem() -> SwiftBNRItem
    {
        // not really immutable
        // it's swift feature
        // see
        // https://developer.apple.com/library/prerelease/ios/documentation/swift/conceptual/swift_programming_language/CollectionTypes.html
        let ramdomAdjectiveList = ["Fluffy", "Rusty", "Shiny"];
        let ramdomNounList = ["Bear", "Spork", "Mac"];

        let adjectiveIndex = Int(arc4random_uniform(UInt32(ramdomAdjectiveList.count)))
        let nounIndex = Int(arc4random_uniform(UInt32(ramdomNounList.count)))

        let randomName = ramdomAdjectiveList[adjectiveIndex] + ramdomNounList[nounIndex]

        let randomValue = arc4random() % 100;

        let upperCaseAlphabet: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        let randomSerialNumber = String(arc4random_uniform(10)) + String(upperCaseAlphabet[Int(arc4random_uniform(26))]) + String(arc4random_uniform(10)) + String(upperCaseAlphabet[Int(arc4random_uniform(26))]) + String(arc4random_uniform(10))

        let newItem = SwiftBNRItem(name: randomName, value: randomValue, sNumber: randomSerialNumber);

        return newItem
    }
```

Getting a random alphabet character in Swift was a difficult part and a slightly off topic. There is some discussions here
[Get nth character of a string in Swift programming language](http://stackoverflow.com/questions/24092884/get-nth-character-of-a-string-in-swift-programming-language). I think there should be a better and easier way then extending String class, but in objective-C…

```objective-c
'A' + arc4random() % 26
```
