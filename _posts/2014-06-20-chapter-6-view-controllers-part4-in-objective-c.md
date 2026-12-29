---
layout: "post"
title: "Chapter 6 View Controllers Part4 in Objective-C"
date: "2014-06-20T13:10:32+09:00"
lang: "en"
permalink: "/blog/2014/06/20/chapter-6-view-controllers-part4-in-objective-c/"
---

## Adding a Local Notification

Objective-C code in the book didn’t work, sending error like

<pre><code class="language-text">2014-06-19 18:52:21.223 HypnoNerd[8232:143698] Attempting to schedule a local notification &lt;UIConcreteLocalNotification: 0xb88a190&gt;{fire date = Thursday, June 19, 2014 at 6:53:17 PM Japan Standard Time, time zone = (null), repeat interval = 0, repeat count = UILocalNotificationInfiniteRepeatCount, next fire date = Thursday, June 19, 2014 at 6:53:17 PM Japan Standard Time, user info = (null)} with an alert but haven't received permission from the user to display alerts</code></pre>

In AppDelegate.m, you need to write to ask the user for the permission

[Ask for User Permission to Recieve Local Notifications on iOS](http://stackoverflow.com/questions/24100313/ask-for-user-permission-to-recieve-local-notifications-on-ios)

<a href="http://stackoverflow.com/questions/24006998/implicit-conversion-of-unsigned-long-uiusernotificationsettings-is-disallow]">implicit conversion of ‘unsigned long ‘UIUserNotificationSettings *’ is disallowed with arc</a>

```objective-c
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];

-- snip

    [[UIApplication sharedApplication] registerUserNotificationSettings:[UIUserNotificationSettings settingsForTypes:(UIUserNotificationTypeSound | UIUserNotificationTypeAlert | UIUserNotificationTypeBadge) categories:nil]];

    return YES;
}
```
