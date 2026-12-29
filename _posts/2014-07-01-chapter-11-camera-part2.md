---
layout: "post"
title: "Chapter 11 Camera Part2"
date: "2014-07-01T18:34:45+09:00"
lang: "en"
permalink: "/blog/2014/07/01/chapter-11-camera-part2/"
---

## Creating BNRImageStore

SwiftBNRImageStore.swift

```swift
import UIKit

let _GlobalImageStoreSharedInstance = SwiftBNRImageStore()

class SwiftBNRImageStore: NSObject {

    class var sharedStore: SwiftBNRImageStore {
        struct Singleton {
            // lazily initiated, thread-safe from 'let'
            static let instance = SwiftBNRImageStore()
        }
        return Singleton.instance
    }

    var _privateDictionary = Dictionary<String, UIImage>()

    var allImages: Dictionary<String, UIImage> {
        return _privateDictionary
    }

    func setImage(image: UIImage, forKey key: String) {
        _privateDictionary.updateValue(image, forKey: key)
    }

    func imageForKey(key: String) -> UIImage? {
        return _privateDictionary[key]
    }

    func deleteImageForKey(key: String) {
        _privateDictionary.removeValueForKey(key)
    }
}
```

SwiftBNRItem.swift

```swift
class SwiftBNRItem: NSObject {
    var itemName: String
    var serialNumber: String
    var valueInDollars: Integer
    var createDate: NSDate
    var itemKey: String

-- snip --

    // Designated initializer for SwiftBNRItem
    init(name: String = "Item", value: Integer = 0, sNumber: String = "")
    {
        itemName = name
        serialNumber = sNumber
        valueInDollars = value
        createDate = NSDate.date()

        let uuid = NSUUID()
        let key = uuid.UUIDString
        itemKey = key

        super.init()
    }
```

SwiftBNRItemStore.swift

```swift
class SwiftBNRItemStore: NSObject {

-- snip --

    func removeItem(item: SwiftBNRItem) {
        for (index, element) in enumerate(_privateItems) {
            if element === item {
                SwiftBNRImageStore.sharedStore.deleteImageForKey(item.itemKey)
                _privateItems.removeAtIndex(index)
            }
        }
    }
```

SwiftBNRDetailViewController.swift

```swift
import UIKit

class SwiftBNRDetailViewController: UIViewController, UINavigationControllerDelegate, UIImagePickerControllerDelegate, UITextFieldDelegate {

-- snip --

    override func viewWillAppear(animated: Bool) {
        super.viewWillAppear(animated);

        self.navigationItem.title = item.itemName

        self.nameField.text = item.itemName
        self.serialNumberField.text = item.serialNumber
        self.valueField.text = "\(item.valueInDollars)"

        let dateFormatter = NSDateFormatter()
        dateFormatter.dateStyle = .MediumStyle
        dateFormatter.timeStyle = .NoStyle
        self.dateLabel.text = "\(dateFormatter.stringFromDate(item.createDate))"

        var itemKey = self.item.itemKey
        var imageToDisplay = SwiftBNRImageStore.sharedStore.imageForKey(itemKey)
        self.imageView.image = imageToDisplay
    }

-- snip --

    func imagePickerController(picker: UIImagePickerController!, didFinishPickingImage image: UIImage!, editingInfo: NSDictionary!){
        SwiftBNRImageStore.sharedStore.setImage(image, forKey: self.item.itemKey)
        self.imageView.image = image

        self.dismissViewControllerAnimated(true, completion: nil)
    }
```
