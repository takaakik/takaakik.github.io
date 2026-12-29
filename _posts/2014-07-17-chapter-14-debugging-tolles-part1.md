---
layout: "post"
title: "Chapter 14 Debugging Tolles Part1"
date: "2014-07-17T18:36:55+09:00"
lang: "en"
permalink: "/blog/2014/07/17/chapter-14-debugging-tolles-part1/"
---

## Allocations instrument

Found out a problem. When you draw some lines and double tap to delete all the lines, not like the code in Objective-C, the memory is NOT deallocated, makes memory leaks. I sure have set weak references to the lines but no success.
Any solutions?
