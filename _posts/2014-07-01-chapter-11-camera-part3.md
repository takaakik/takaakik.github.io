---
layout: "post"
title: "Chapter 11 Camera Part3"
date: "2014-07-01T18:35:25+09:00"
lang: "en"
permalink: "/blog/2014/07/01/chapter-11-camera-part3/"
---

## Dismissing the Keyboard

SwiftBNRDetailViewController.swift

```swift
import UIKit

class SwiftBNRDetailViewController: UIViewController, UINavigationControllerDelegate, UIImagePickerControllerDelegate, UITextFieldDelegate {

-- snip --

    func textFieldShouldReturn(textField: UITextField) {
        textField.resignFirstResponder()
    }

    @IBAction func backgroundTapped(sender : AnyObject) {
        self.view.endEditing(true)
    }
```
