---
title: "Tutorial 3: a C# caller"
description: Third step of the stock application - a COBOL program that sells an item, called from a C# program that then runs the report.
sidebar:
  order: 3
---

The first two steps made [the data file](../data-file/) and [the report](../report/). In this step a C# program sells items: COBOL changes the
file, and C# decides what to sell and shows the answer.

## Sell an item from C#

`sell.cob` is a program to be called. It takes an item number and a quantity, and returns the quantity that is left. Save it in the
directory `stock`:

<!-- example: after tutorial/report.md#write-the-report -->

```cobol title="sell.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ITEMS ASSIGN TO "items.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS ITEM-NUMBER
               FILE STATUS IS ITEMS-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD ITEMS.
           COPY "item.cpy".
       WORKING-STORAGE SECTION.
       01 ITEMS-STATUS       PIC XX.
       LINKAGE SECTION.
       01 WANTED-NUMBER      PIC 9(4).
       01 SOLD-QUANTITY      PIC 9(4).
       01 QUANTITY-LEFT      PIC S9(4).
          88 NO-SUCH-ITEM    VALUE -1.
          88 NOT-ENOUGH      VALUE -2.
          88 FILE-ERROR      VALUE -3.
       PROCEDURE DIVISION USING BY VALUE WANTED-NUMBER SOLD-QUANTITY
                          RETURNING QUANTITY-LEFT.
       MAIN-PARAGRAPH.
           OPEN I-O ITEMS
           IF ITEMS-STATUS NOT = "00"
               SET FILE-ERROR TO TRUE
               GOBACK
           END-IF
           MOVE WANTED-NUMBER TO ITEM-NUMBER
           READ ITEMS
           EVALUATE TRUE
               WHEN ITEMS-STATUS = "23"
                   SET NO-SUCH-ITEM TO TRUE
               WHEN ITEMS-STATUS NOT = "00"
                   SET FILE-ERROR TO TRUE
               WHEN ITEM-QUANTITY < SOLD-QUANTITY
                   SET NOT-ENOUGH TO TRUE
               WHEN OTHER
                   SUBTRACT SOLD-QUANTITY FROM ITEM-QUANTITY
                   REWRITE ITEM-RECORD
                   IF ITEMS-STATUS = "00"
                       MOVE ITEM-QUANTITY TO QUANTITY-LEFT
                   ELSE
                       SET FILE-ERROR TO TRUE
                   END-IF
           END-EVALUATE
           CLOSE ITEMS
           GOBACK.
```

Compile it and the report into a directory `lib` beside the directory `stock`:

```bash
cobol sell.cob -o ../lib/sell.dll
cobol report.cob -o ../lib/report.dll
```

`Shop.cs` calls the two programs. Save it in a third directory, `shop`:

```csharp title="Shop.cs"
using System;
using WiseOwl.Cobol.Runtime.Control;

public static class Shop
{
    public static void Main()
    {
        RunUnit.Run(_ =>
        {
            Sell(1001, 2);
            Sell(1003, 8);
            Sell(1009, 1);
            Cobol.report.STOCK_REPORT.Call();
        });
    }

    private static void Sell(int number, int quantity)
    {
        int left = (int)Cobol.sell.SELL.Call(number, quantity);
        Console.WriteLine(left switch
        {
            -1 => $"{number}: no such item",
            -2 => $"{number}: fewer than {quantity} in stock",
            -3 => $"{number}: the file could not be used",
            _ => $"{number}: {quantity} sold, {left} left",
        });
    }
}
```

`shop.csproj` is in the same directory. It names the COBOL assemblies and the runtime library, which the compiler wrote beside them:

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net11.0</TargetFramework>
  </PropertyGroup>
  <ItemGroup>
    <Reference Include="sell" HintPath="../lib/sell.dll" />
    <Reference Include="report" HintPath="../lib/report.dll" />
    <Reference Include="WiseOwl.Cobol.Runtime" HintPath="../lib/WiseOwl.Cobol.Runtime.dll" />
  </ItemGroup>
</Project>
```

The programs look for `items.dat` in the current directory, so run the application from `stock`:

```bash
dotnet run --project ../shop
```

It prints:

```text title="Output"
1001: 2 sold, 10 left
1003: fewer than 8 in stock
1009: no such item
stock.txt written
```

The report now shows 10 hammers:

```text title="Contents of stock.txt"
Stock by group                       Page  1
Group    Item             Quantity     Value

Paint    Paint white            30    382.50
         Varnish                 9    138.60
         Total                        521.10

Tools    Hammer                 10    185.00
         Pliers                 20    199.00
         Saw                     7    168.00
         Total                        552.00

All items                           1,073.10
```

How the two sides meet:

- Every COBOL program is a class `Cobol.<assembly>.<NAME>` with a method `Call`. A hyphen becomes `_`: `STOCK-REPORT` is `STOCK_REPORT`.
- `BY VALUE` and `RETURNING` make `Call` an ordinary method: two integers in, one integer out. .NET types and COBOL descriptions correspond as
  [.NET interoperability](../../dotnet-interop/#how-parameters-and-results-are-typed) says.
- `RunUnit.Run` begins a run unit and ends it. Its programs keep their data between the calls, and files still open are closed at its end.
- The condition-names (level 88) of `QUANTITY-LEFT` name the special answers. `SET NOT-ENOUGH TO TRUE` stores -2.

## Where to go from here

- [Deployment](../../deployment/) copies the application to another machine.
- [Find an error in a program](../../user-guide/debugging/) shows how to find the statement that went wrong.
- [Exceptions and checking](../../user-guide/exceptions/) shows how a program handles an error that no FILE STATUS item reports.
- [Separately compiled units](../../separately-compiled-units/) says how one COBOL program finds another that it calls.
