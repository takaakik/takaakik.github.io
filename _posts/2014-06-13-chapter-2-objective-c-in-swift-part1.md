---
layout: "post"
title: "Chapter 2: Objective-C in Swift Part1"
date: "2014-06-13T17:23:35+09:00"
lang: "en"
permalink: "/blog/2014/06/13/chapter-2-objective-c-in-swift-part1/"
---

Chapter 2: Objective-C

Array handling

Objective-C code

```objective-c
#import <Foundation/Foundation.h>

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        NSMutableArray *items = [[NSMutableArray alloc] init];

        [items addObject:@"One"];
        [items addObject:@"Two"];
        [items addObject:@"Three"];

        [items insertObject:@"Zero" atIndex:0];

        for (NSString *item in items) {
            NSLog(@"%@", item);
        }

        items = nil;
    }
    return 0;
}
```

Swift code

```swift
import Foundation

var items = String[]()

items.append("One");
items.append("Two");
items.append("Three");

items.insert("Zero", atIndex:0);

for item in items{
    println(item);
}
```
