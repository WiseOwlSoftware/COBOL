      *>--- conformance-case
      *> id: suite14_class_numeric_of_each_usage
      *> rules: [2002-GR-8.5.2-T3.6, 2014-GR-8.5.2-T3.6,
      *>    GR-8.5.2.1-T2.7]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.3-22, A.3-23]
      *> source-format: fixed
      *>---
      *> §2014:8.5.2 Table 3 (§2002:8.5.2 Table 3, §2023:8.5.2.1 Table
      *> 2): a data item of the category numeric is of the class
      *> numeric.
      *> ADD, whose operands shall be numeric, takes an item of usage
      *> DISPLAY, NATIONAL, BINARY and PACKED-DECIMAL and one of usage
      *> FLOAT-LONG. 1 + 2 + 3 + 4 + 5 is 15. The class condition
      *> NUMERIC, legal for an item whose category is numeric, is true
      *> for the first four.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WB0478E1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC 9 VALUE 1.
       01  V PIC 9 USAGE NATIONAL VALUE 2.
       01  B PIC 9 USAGE BINARY VALUE 3.
       01  K PIC 9 USAGE PACKED-DECIMAL VALUE 4.
       01  L USAGE FLOAT-LONG.
       01  R PIC 99.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO L
           ADD D V B K L GIVING R
           MOVE R TO R-E
           DISPLAY R-E
           IF D IS NUMERIC DISPLAY "DISPLAY" END-IF
           IF V IS NUMERIC DISPLAY "NATIONAL" END-IF
           IF B IS NUMERIC DISPLAY "BINARY" END-IF
           IF K IS NUMERIC DISPLAY "PACKED-DECIMAL" END-IF
           STOP RUN.
