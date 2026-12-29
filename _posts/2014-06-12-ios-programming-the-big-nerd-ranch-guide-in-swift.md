---
layout: "post"
title: "iOS Programming: The Big Nerd Ranch Guide in Swift"
date: "2014-06-12T18:42:33+09:00"
lang: "en"
permalink: "/blog/2014/06/12/ios-programming-the-big-nerd-ranch-guide-in-swift/"
---

*iOS Programming:The Big Nerd Ranch Guide, 4th Edition* seems to have a good reputation on some book reviews.
I’m translating some example codes in Objective-C to Apple’s new programming language Swift.

First chapter: Quiz app

AppDelegate.swift in Swift

```swift
class AppDelegate: UIResponder, UIApplicationDelegate {

var window: UIWindow?

func application(application: UIApplication, didFinishLaunchingWithOptions launchOptions: NSDictionary?) -> Bool {
    self.window = UIWindow(frame: UIScreen.mainScreen().bounds)
    // Override point for customization after application launch.

    var appBundle = NSBundle.mainBundle()
    var controller: QuizViewController = QuizViewController(nibName: "QuizViewController", bundle: appBundle)
    self.window!.rootViewController = controller

    self.window!.backgroundColor = UIColor.whiteColor()
    self.window!.makeKeyAndVisible()
    return true
}
```

QuizViewController.swift

```swift
import UIKit

class QuizViewController: UIViewController {

    var currentQuestionIndex = 0
    var questions = [0: "From what awamori is made?", 1: "What is 7+8?", 2: "What is the capital of Hyogo?",]
    var answers = [0: "Sugar canes", 1: "15", 2: "Kobe",]

    @IBOutlet var questionLabel: UILabel
    @IBOutlet var answerLabel: UILabel

-- snip --

    @IBAction func showQuestion(AnyObject) {
        // Step to the next question
        currentQuestionIndex++

        // Am I past the last question?
        if (currentQuestionIndex == questions.count) {
            // Go back to the first question
            currentQuestionIndex = 0;
        }

        // Get the string at that index in the question array
        var question = questions[currentQuestionIndex]

        // Display the string in the question label
        questionLabel.text = question

        // Reset th answer label
        answerLabel.text = "???"
    }

    @IBAction func showAnswer(AnyObject) {
        // What is the answer to the current question?
        var answer = answers[currentQuestionIndex]

        // Display it in the answer label
        answerLabel.text = answer;
    }
}
```
