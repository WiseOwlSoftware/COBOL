      *>--- conformance-case
      *> id: pb9103_numeric_item_with_space
      *> rules: [GR-8.8.4.2.5-p2, GR-8.3.3.6.4-5,
      *>    2014-GR-8.8.4.1.1.4-p2, 2014-GR-8.3.1.2.5.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9103. SPACE is an alphanumeric figurative constant
      *> (§2014:8.3.1.2.5.3 GR1, GR4), and a relation of an integer
      *> numeric item of usage display with an alphanumeric operand
      *> is defined: the item is treated as moved to an alphanumeric
      *> item of its size (§2014:8.8.4.1.1.4). So N = SPACE compares
      *> "000" with three spaces.
      *> LINE 1: 000 is not spaces. LINE 2: a group move puts spaces
      *> in N, and N reads equal. LINE 3: SPACE as the first operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9103BN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 N PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N = SPACE DISPLAY "1 EQUAL" ELSE DISPLAY "1 NOT".
           MOVE SPACES TO G.
           IF N = SPACE DISPLAY "2 EQUAL" ELSE DISPLAY "2 NOT".
           MOVE "012" TO G.
           IF SPACES = N DISPLAY "3 EQUAL" ELSE DISPLAY "3 NOT".
           STOP RUN.
