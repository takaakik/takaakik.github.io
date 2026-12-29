---
layout: "post"
title: "Chapter 11 Camera Part1"
date: "2014-06-30T17:42:10+09:00"
lang: "en"
permalink: "/blog/2014/06/30/chapter-11-camera-part1/"
---

## Taking Pictures and UIImagePickerController

SwiftBNRDetailViewController.swift

```swift
import UIKit

class SwiftBNRDetailViewController: UIViewController, UINavigationControllerDelegate, UIImagePickerControllerDelegate {

    @IBOutlet var nameField : UITextField
    @IBOutlet var serialNumberField : UITextField
    @IBOutlet var valueField : UITextField
    @IBOutlet var dateLabel : UILabel
    @IBOutlet var imageView : UIImageView
    @IBOutlet var toolBar : UIToolbar

-- snip --

    @IBAction func takePicture(sender : AnyObject) {
        let imagePicker = UIImagePickerController()
        if (UIImagePickerController.isSourceTypeAvailable(UIImagePickerControllerSourceType.Camera)) {
            imagePicker.sourceType = UIImagePickerControllerSourceType.Camera
        } else {
            imagePicker.sourceType = UIImagePickerControllerSourceType.PhotoLibrary
        }

        imagePicker.delegate = self
        self.presentViewController(imagePicker, animated: true, completion: nil)
    }

    func imagePickerController(picker: UIImagePickerController!, didFinishPickingImage image: UIImage!, editingInfo: NSDictionary!){
        self.imageView.image = image

        self.dismissViewControllerAnimated(true, completion: nil)
    }
```
