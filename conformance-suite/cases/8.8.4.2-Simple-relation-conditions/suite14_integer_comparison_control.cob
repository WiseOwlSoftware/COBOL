      *>--- conformance-case
      *> id: suite14_integer_comparison_control
      *> rules: [2002-SR-8.8.4.1.1.4-p1, 2014-SR-8.8.4.1.1.4-p1,
      *>    SR-8.8.4.2.5-p1, 2002-GR-8.8.4.1.1.4-p2,
      *>    2014-GR-8.8.4.1.1.4-p2, GR-8.8.4.2.5-p2,
      *>    2002-SR-8.8.4.1.1-6, 2014-SR-8.8.4.1.1-6]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.1.4 (§2002:8.8.4.1.1.4, §2023:8.8.4.2.5): an
      *> integer literal or an integer item of usage display or
      *> national is compared with an alphanumeric or national operand
      *> "as though it were moved, according to the rules of the MOVE
      *> statement," to an item of as many characters as the integer
      *> has digits, of the class of the other operand.
      *> Items of three digits holding 5 are 005, equal to "005" and
      *> N"005" and not to "5". The literal 5 has one digit and equals
      *> "5" and N"5" and not "005". The sign of the item holding -5 is
      *> not moved. Control of the suite14-integer-comparison tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W97B9F12.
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
           IF D3 = X3 DISPLAY "END" END-IF
           ADD D2V1 TO C3
           STOP RUN.
