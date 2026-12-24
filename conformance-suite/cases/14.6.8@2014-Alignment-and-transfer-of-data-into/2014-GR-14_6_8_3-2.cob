      *>--- conformance-case
      *> id: 2014-GR-14_6_8_3-2
      *> rules: [2014-GR-14.6.8.3-2]
      *> accept: [2014]
      *> requires: [2014-A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.8.3 GR2 (Alignment and transfer of data into data
      *> items). An output test: the program must translate and run at
      *> 2014 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by
      *> inventory-2014 r15 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> draft 2014-GR-14.6.8.3-2: insertion editing in the significand
      *> of a floating-point numeric-edited item
      *> 2014-GR-14.6.8.3-2
      *> B / , 0 in the significand; TYPE and SAME AS copies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC +9B9/9,9E+99.
       01 B PIC +9.90999E+99.
       01 T1 TYPEDEF PIC +9(3).9B9E+99.
       01 C TYPE T1.
       01 D SAME AS C.
       01 S PIC S9(3)V9(3) VALUE -123.456.
       01 F USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       M1.
           MOVE 12345.678 TO A DISPLAY "[" A "]"
           MOVE 1.2345 TO B DISPLAY "[" B "]"
           MOVE S TO C DISPLAY "[" C "]"
           MOVE 0.00123456 TO D DISPLAY "[" D "]"
           MOVE 1.5E+20 TO F
           MOVE F TO D DISPLAY "[" D "]"
           MOVE 0 TO A DISPLAY "[" A "]"
           STOP RUN.
