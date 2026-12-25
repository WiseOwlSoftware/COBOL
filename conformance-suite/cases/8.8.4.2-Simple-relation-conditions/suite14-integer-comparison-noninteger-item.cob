      *>--- conformance-case
      *> id: suite14-integer-comparison-noninteger-item
      *> rules: [2002-SR-8.8.4.1.1.4-p1, 2014-SR-8.8.4.1.1.4-p1,
      *>    SR-8.8.4.2.5-p1, 2002-SR-8.8.4.1.1-6, 2014-SR-8.8.4.1.1-6,
      *>    GR-8.8.4.2.1-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the descriptions
      *>    of the two operands show that neither pair is permitted"}
      *> control: suite14_integer_comparison_control
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.1.4 (§2002:8.8.4.1.1.4, §2023:8.8.4.2.5): "The
      *> numeric integer operand shall be an integer literal or an
      *> integer numeric data item of usage display or national." The
      *> numeric operand of the marked relation is an item with a
      *> decimal position.
      *> §2023:8.8.4.2.1 GR6 permits the comparison of "Two operands
      *> where one is a numeric integer and the other is class
      *> alphanumeric or national", so not of this item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12B6764.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D3 PIC 9(3) VALUE 5.
       01  S3 PIC S9(3) VALUE -5.
       01  V3 PIC 9(3) USAGE NATIONAL VALUE 5.
       01  D2V1 PIC 99V9 VALUE 0.5.
       01  C3 PIC 9(3) USAGE BINARY VALUE 5.
       01  X3 PIC X(3) VALUE "005".
       01  N3 PIC N(3) VALUE N"005".
       01  X1 PIC X VALUE "5".
       01  N1 PIC N VALUE N"5".
       PROCEDURE DIVISION.
       MAIN-P.
           IF D3 = X3 DISPLAY "DISPLAY ITEM, X" END-IF
           IF D3 = N3 DISPLAY "DISPLAY ITEM, N" END-IF
           IF V3 = X3 DISPLAY "NATIONAL ITEM, X" END-IF
           IF V3 = N3 DISPLAY "NATIONAL ITEM, N" END-IF
           IF S3 = X3 DISPLAY "SIGNED ITEM, X" END-IF
           IF D3 NOT = "5" DISPLAY "THREE DIGITS" END-IF
           IF 5 = X1 DISPLAY "LITERAL, X" END-IF
           IF 5 = N1 DISPLAY "LITERAL, N" END-IF
           IF 5 NOT = X3 DISPLAY "ONE DIGIT" END-IF
<<         IF D2V1 = X3 DISPLAY "END" END-IF
           ADD D2V1 TO C3
           STOP RUN.
