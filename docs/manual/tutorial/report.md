---
title: "Tutorial 2: a report"
description: Second step of the stock application - sort the items by group and write a report with headings and totals.
sidebar:
  order: 2
---

[Step 1](../data-file/) stored the items of the shop in `items.dat`. This step writes a report: the items of each group, the value of each
group and the value of the whole stock.

In COBOL you describe a report, and do not program it. The report section says what a page looks like, where each value comes from, and which
values are added up. The program then gives it the records one by one.

## Write the report

Save this as `report.cob` in the directory `stock`:

<!-- example: after tutorial/data-file.md#store-the-items -->

```cobol title="report.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOCK-REPORT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ITEMS ASSIGN TO "items.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS ITEM-NUMBER
               FILE STATUS IS ITEMS-STATUS.
           SELECT SORT-FILE ASSIGN TO "sort.tmp".
           SELECT REPORT-FILE ASSIGN TO "stock.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS REPORT-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD ITEMS.
           COPY "item.cpy".
       SD SORT-FILE.
           COPY "item.cpy" REPLACING LEADING ==ITEM== BY ==SORT==.
       FD REPORT-FILE
           REPORT IS STOCK.
       WORKING-STORAGE SECTION.
       01 ITEMS-STATUS       PIC XX.
       01 REPORT-STATUS      PIC XX.
       01 ITEM-VALUE         PIC 9(6)V99.
       01 SORT-END           PIC X VALUE "N".
       REPORT SECTION.
       RD STOCK
           CONTROLS ARE FINAL SORT-GROUP
           PAGE LIMIT IS 60 LINES
           HEADING 1
           FIRST DETAIL 4.
       01 TYPE IS PAGE HEADING.
          05 LINE 1.
             10 COLUMN 1     PIC X(14) VALUE "Stock by group".
             10 COLUMN 38    PIC X(4)  VALUE "Page".
             10 COLUMN 43    PIC Z9    SOURCE IS PAGE-COUNTER.
          05 LINE 2.
             10 COLUMN 1     PIC X(5)  VALUE "Group".
             10 COLUMN 10    PIC X(4)  VALUE "Item".
             10 COLUMN 27    PIC X(8)  VALUE "Quantity".
             10 COLUMN 40    PIC X(5)  VALUE "Value".
       01 ITEM-DETAIL TYPE IS DETAIL.
          05 LINE PLUS 1.
             10 COLUMN 1     PIC X(8)  SOURCE IS SORT-GROUP
                                       GROUP INDICATE.
             10 COLUMN 10    PIC X(16) SOURCE IS SORT-NAME.
             10 COLUMN 31    PIC ZZZ9  SOURCE IS SORT-QUANTITY.
             10 COLUMN 36    PIC ZZ,ZZ9.99 SOURCE IS ITEM-VALUE.
       01 TYPE IS CONTROL FOOTING SORT-GROUP NEXT GROUP PLUS 1.
          05 LINE PLUS 1.
             10 COLUMN 10    PIC X(5)  VALUE "Total".
             10 GROUP-VALUE COLUMN 36 PIC ZZ,ZZ9.99
                                       SUM ITEM-VALUE.
       01 TYPE IS CONTROL FOOTING FINAL.
          05 LINE PLUS 2.
             10 COLUMN 1     PIC X(9)  VALUE "All items".
             10 COLUMN 36    PIC ZZ,ZZ9.99 SUM GROUP-VALUE.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           SORT SORT-FILE
               ON ASCENDING KEY SORT-GROUP SORT-NUMBER
               USING ITEMS
               OUTPUT PROCEDURE IS WRITE-REPORT
           IF ITEMS-STATUS NOT = "00"
               DISPLAY "items.dat: I-O status " ITEMS-STATUS
               STOP RUN WITH ERROR STATUS 1
           END-IF
           DISPLAY "stock.txt written"
           GOBACK.
       WRITE-REPORT.
           OPEN OUTPUT REPORT-FILE
           IF REPORT-STATUS NOT = "00"
               DISPLAY "stock.txt: I-O status " REPORT-STATUS
               STOP RUN WITH ERROR STATUS 1
           END-IF
           INITIATE STOCK
           PERFORM UNTIL SORT-END = "Y"
               RETURN SORT-FILE
                   AT END
                       MOVE "Y" TO SORT-END
                   NOT AT END
                       COMPUTE ITEM-VALUE =
                           SORT-QUANTITY * SORT-PRICE
                       GENERATE ITEM-DETAIL
               END-RETURN
           END-PERFORM
           TERMINATE STOCK
           CLOSE REPORT-FILE.
```

`cobol report.cob --run` prints:

```text title="Output"
stock.txt written
```

and `stock.txt` holds:

```text title="Contents of stock.txt"
Stock by group                       Page  1
Group    Item             Quantity     Value

Paint    Paint white            30    382.50
         Varnish                 9    138.60
         Total                        521.10

Tools    Hammer                 12    222.00
         Pliers                 20    199.00
         Saw                     7    168.00
         Total                        589.00

All items                           1,110.10
```

What is new in this program:

- `COPY ... REPLACING LEADING ==ITEM== BY ==SORT==` uses the copybook a second time with other names: `ITEM-GROUP` becomes `SORT-GROUP`.
- `SORT` reads `items.dat` itself (`USING`), orders the records by group and number, and performs `WRITE-REPORT`, where `RETURN` gives the
  records back one by one. `sort.tmp` is only a name: the file does not appear in the directory.
- `SORT` also opens and closes `items.dat`, so the program tests the status after it. Without the file it is `35`, no report is written, and the
  program ends with status 1.
- `RD STOCK` describes the report. `CONTROLS ARE FINAL SORT-GROUP` says that a total is wanted at each change of the group, and one at the end.
- `GENERATE ITEM-DETAIL` writes a line for an item. A new group, a new page and the totals need no statement: `SUM` adds the values, and each
  CONTROL FOOTING is written when its group ends.
- `GROUP INDICATE` prints the group on its first line only.
- `INITIATE` starts the report and `TERMINATE` writes the last totals.

## Try it

Change `items.txt`, run `load.cob` and `report.cob` again, and look at `stock.txt`. A group with a different name gets its own total, and more
than one page of items gets a heading on each page.

## Next

[Step 3](../call-from-csharp/) changes the stock from a C# program and writes the report again.
