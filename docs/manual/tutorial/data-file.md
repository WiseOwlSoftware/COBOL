---
title: "Tutorial 1: a data file"
description: Build a small stock application. First step - read a text file, check it, and store its records in an indexed file.
sidebar:
  order: 1
---

This tutorial builds a small application for the stock of a shop, in three steps:

1. a program that checks a text file and stores its items in a data file, and one that lists them (this page);
2. a [report](../report/) of the stock by group, with totals;
3. a [C# program](../call-from-csharp/) that calls COBOL to sell an item.

You need the `cobol` command ([Install](../../install/)) and, for the third step, the .NET SDK. [Getting started](../../getting-started/) explains
the parts of a program; this tutorial does not repeat it. The programs are COBOL 2023, in fixed form.

Make an empty directory named `stock`, and work in it.

## Store the items

Four programs of the application use the same record, so its description stands in a file of its own, a copybook. Save it as `item.cpy`:

```cobol title="item.cpy"
       01 ITEM-RECORD.
          05 ITEM-NUMBER    PIC X(4).
          05 ITEM-NAME      PIC X(16).
          05 ITEM-GROUP     PIC X(8).
          05 ITEM-QUANTITY  PIC 9(4).
          05 ITEM-PRICE     PIC 9(4)V99.
```

`items.txt` holds the items, one on a line: number, name, group, quantity and price. Two lines have a mistake.

```text title="items.txt"
2001,Paint white,Paint,30,12.75
1001,Hammer,Tools,12,18.50
1003,Saw,Tools,7,24.00
2004,Brush,Paint,many,3.20
2002,Varnish,Paint,9,15.40
1004,Drill,Tools,-3,89.00
1002,Pliers,Tools,20,9.95
```

`load.cob` reads the lines and stores each correct item in `items.dat`:

```cobol title="load.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOAD-ITEMS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ITEM-LINES ASSIGN TO "items.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS LINES-STATUS.
           SELECT ITEMS ASSIGN TO "items.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS ITEM-NUMBER
               FILE STATUS IS ITEMS-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD ITEM-LINES.
       01 ITEM-LINE          PIC X(80).
       FD ITEMS.
           COPY "item.cpy".
       WORKING-STORAGE SECTION.
       01 LINES-STATUS       PIC XX.
       01 ITEMS-STATUS       PIC XX.
       01 LINE-TEXTS.
          05 NUMBER-TEXT     PIC X(80).
          05 NAME-TEXT       PIC X(80).
          05 GROUP-TEXT      PIC X(80).
          05 QUANTITY-TEXT   PIC X(80).
          05 PRICE-TEXT      PIC X(80).
       01 LINE-CORRECT       PIC X.
       01 STORED-COUNT       PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           OPEN INPUT ITEM-LINES
           IF LINES-STATUS NOT = "00"
               DISPLAY "items.txt: I-O status " LINES-STATUS
               STOP RUN WITH ERROR STATUS 1
           END-IF
           OPEN OUTPUT ITEMS
           IF ITEMS-STATUS NOT = "00"
               DISPLAY "items.dat: I-O status " ITEMS-STATUS
               STOP RUN WITH ERROR STATUS 1
           END-IF
           READ ITEM-LINES
           PERFORM UNTIL LINES-STATUS NOT = "00"
               PERFORM STORE-ITEM
               READ ITEM-LINES
           END-PERFORM
           IF LINES-STATUS NOT = "10"
               DISPLAY "items.txt: I-O status " LINES-STATUS
               STOP RUN WITH ERROR STATUS 1
           END-IF
           CLOSE ITEM-LINES ITEMS
           DISPLAY STORED-COUNT " items stored"
           GOBACK.
       STORE-ITEM.
           MOVE SPACES TO LINE-TEXTS
           MOVE "Y" TO LINE-CORRECT
           UNSTRING ITEM-LINE DELIMITED BY ","
               INTO NUMBER-TEXT NAME-TEXT GROUP-TEXT
                    QUANTITY-TEXT PRICE-TEXT
               ON OVERFLOW
                   MOVE "N" TO LINE-CORRECT
               NOT ON OVERFLOW
                   PERFORM FILL-RECORD
           END-UNSTRING
           IF LINE-CORRECT = "N"
               DISPLAY "refused: " FUNCTION TRIM(ITEM-LINE)
           ELSE
               WRITE ITEM-RECORD
                   INVALID KEY
                       DISPLAY "stored twice: " ITEM-NUMBER
                   NOT INVALID KEY
                       ADD 1 TO STORED-COUNT
               END-WRITE
           END-IF.
       FILL-RECORD.
           IF FUNCTION TEST-NUMVAL(QUANTITY-TEXT) NOT = 0
               OR FUNCTION TEST-NUMVAL(PRICE-TEXT) NOT = 0
               MOVE "N" TO LINE-CORRECT
           ELSE
               MOVE NUMBER-TEXT TO ITEM-NUMBER
               MOVE NAME-TEXT TO ITEM-NAME
               MOVE GROUP-TEXT TO ITEM-GROUP
               COMPUTE ITEM-QUANTITY = FUNCTION NUMVAL(QUANTITY-TEXT)
               COMPUTE ITEM-PRICE = FUNCTION NUMVAL(PRICE-TEXT)
               IF ITEM-NUMBER NOT NUMERIC
                   OR ITEM-NUMBER NOT = NUMBER-TEXT
                   OR ITEM-NAME NOT = NAME-TEXT
                   OR ITEM-GROUP NOT = GROUP-TEXT
                   OR ITEM-QUANTITY NOT =
                       FUNCTION NUMVAL(QUANTITY-TEXT)
                   OR ITEM-PRICE NOT = FUNCTION NUMVAL(PRICE-TEXT)
                   MOVE "N" TO LINE-CORRECT
               END-IF
           END-IF.
```

`cobol load.cob --run` prints:

```text title="Output"
refused: 2004,Brush,Paint,many,3.20
refused: 1004,Drill,Tools,-3,89.00
0005 items stored
```

What the program does:

- `ORGANIZATION IS INDEXED` makes `items.dat` a file whose records are found by a key, here the item number. A key is text, so the number is `PIC X(4)`: the program never
  calculates with it. `ACCESS MODE IS RANDOM` lets
  the program write them in any order.
- Each file has a FILE STATUS item. After every statement for the file it holds the I-O status: `00` is success, and `10` is the end of the file.
- After the loop the status must be `10`. Another one means that a line could not be read whole, such as one longer than the 80 characters of `ITEM-LINE`.
- `UNSTRING` takes the line apart at the commas. Each text item is as long as the line, so nothing is lost here. `ON OVERFLOW` is taken when the
  line has a sixth part.
- `TEST-NUMVAL` returns 0 for a text that is a number. Test text from outside before `NUMVAL` converts it.
- The last IF asks whether the record holds what the line says. It must, because COBOL stores a value that does not fit without a message: the
  number `12345` would become `1234`, the quantity -3 would become 3 and 1.5 would become 1, and the price 99999.99 would become 9999.99.
- `INVALID KEY` is taken when the file already has a record with that number.

`OPEN OUTPUT` makes the file new each time, so you can correct `items.txt` and run the program again.

## List the items

`list.cob` reads the data file from its first record to its last:

<!-- example: after tutorial/data-file.md#store-the-items -->

```cobol title="list.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LIST-ITEMS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ITEMS ASSIGN TO "items.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS ITEM-NUMBER
               FILE STATUS IS ITEMS-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD ITEMS.
           COPY "item.cpy".
       WORKING-STORAGE SECTION.
       01 ITEMS-STATUS       PIC XX.
       01 PRICE-SHOWN        PIC Z,ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           OPEN INPUT ITEMS
           IF ITEMS-STATUS NOT = "00"
               DISPLAY "items.dat: I-O status " ITEMS-STATUS
               STOP RUN WITH ERROR STATUS 1
           END-IF
           READ ITEMS NEXT RECORD
           PERFORM UNTIL ITEMS-STATUS NOT = "00"
               MOVE ITEM-PRICE TO PRICE-SHOWN
               DISPLAY ITEM-NUMBER " " ITEM-NAME " " ITEM-QUANTITY
                   " " PRICE-SHOWN
               READ ITEMS NEXT RECORD
           END-PERFORM
           CLOSE ITEMS
           GOBACK.
```

`cobol list.cob --run` prints the items in the order of their numbers, whatever the order of the text file was:

```text title="Output"
1001 Hammer           0012    18.50
1002 Pliers           0020     9.95
1003 Saw              0007    24.00
2001 Paint white      0030    12.75
2002 Varnish          0009    15.40
```

The PICTURE of `PRICE-SHOWN` puts in the decimal point and takes away the leading zeros. The price in the file has neither: it is six digits.

## Next

[Step 2](../report/) writes a report from this file. To read more: [File types](../../user-guide/file-types/) describes every organization and every
I-O status, and [Source format and COPY libraries](../../user-guide/source-format/) says where a copybook is looked for.
