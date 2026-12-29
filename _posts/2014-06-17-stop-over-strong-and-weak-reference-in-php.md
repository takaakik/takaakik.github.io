---
layout: "post"
title: "Stop Over: Strong and Weak Reference in PHP"
date: "2014-06-17T13:45:11+09:00"
lang: "en"
permalink: "/blog/2014/06/17/stop-over-strong-and-weak-reference-in-php/"
---

How does PHP handle a reference cycle?
Wrote some code for verification.

```php
<?php
class PHPBNRItem {
    var $name;

    var $containedItem;
    var $container;

    function __construct($name = "") {
        $this->name = $name;
        echo "Constructing " . $this->name . "\n";
    }

    public function __destruct() {
        echo "Destroying " . $this->name . "\n";
    }
}

$items = array();

$backpack = new PHPBNRItem("Backpack");
$items[] =& $backpack;

$calculator = new PHPBNRItem("Calculator");
$items[] =& $calculator;

$backpack->containedItem =& $calculator;
$calculator->container =& $backpack;

echo '<pre>';
var_dump($backpack);
echo '</pre>';

unset($items);
?>
```

output will be like

```text
Constructing Backpack
Constructing Calculator
object(PHPBNRItem)#1 (3) {
  ["name"]=>
  string(8) "Backpack"
  ["containedItem"]=>
  &object(PHPBNRItem)#2 (3) {
    ["name"]=>
    string(10) "Calculator"
    ["containedItem"]=>
    NULL
    ["container"]=>
    *RECURSION*
  }
  ["container"]=>
  NULL
}
Destroying Backpack
Destroying Calculator
```

destructor is called OK without any weakrefs.
`*RECURSION*` suggests that PHP garbage seems to be able to handle a reference cycle?

> Traditionally, reference counting memory mechanisms, such as that used previously by PHP, fail to address circular reference memory leaks. As of 5.3.0 PHP however implements the synchronous algorithm from the » Concurrent Cycle Collection in Reference Counted Systems paper which addresses that issue.

[Collecting Cycles ](http://www.php.net/manual/en/features.gc.collecting-cycles.php)
