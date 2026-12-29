---
layout: "post"
title: "Chapter 2: Objective-C in Swift Part3"
date: "2014-06-13T17:45:48+09:00"
lang: "en"
permalink: "/blog/2014/06/13/chapter-2-objective-c-in-swift-part3/"
---

main is way much shorter in Swift then that of objective-C, and hopefully clearer.

In Swift, if “Target Membership” is set to the same project, importing is unnecessary.

main.m

```objective-c
#import <Foundation/Foundation.h>
#import "BNRItem.h"

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        BNRItem *item = [[BNRItem alloc] initWithItemName:@"Red Sofa"
                                           valueInDollars:100
                                             serialNumber:@"A1B2C"];
        NSLog(@"%@", item);

        BNRItem *itemWithName = [[BNRItem alloc] initWithItemName:@"Blue Sofe"];
        NSLog(@"%@", itemWithName);

        BNRItem *itemWithNoName = [[BNRItem alloc] init];
        NSLog(@"%@", itemWithNoName);

        items = nil;
    }
    return 0;
}
```

main.swift

```swift
import Foundation

var item = SwiftBNRItem(name: "Blue Sofa", value: 200, sNumber: "D3E4F");
println("\(item.description)")

var itemWithName = SwiftBNRItem(name: "Yellow Sofa");
println("\(itemWithName.description)")

var itemWithNoName = SwiftBNRItem();
println("\(itemWithNoName.description)")
```
