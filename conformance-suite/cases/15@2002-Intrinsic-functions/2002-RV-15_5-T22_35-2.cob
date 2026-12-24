      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_35-2
      *> rules: [2002-RV-15.5-T22.35, 2014-RV-15.6-T22.41]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 35 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCDRAFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X(3) VALUE "abc".
       01 A2 PIC X(3) VALUE "abd".
       01 A3 PIC X(6) VALUE "abc   ".
       01 LE PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY "LT=" FUNCTION LOCALE-COMPARE(A1 A2)
           DISPLAY "GT=" FUNCTION LOCALE-COMPARE(A2 A1)
           DISPLAY "EQ=" FUNCTION LOCALE-COMPARE(A1 A3)
           MOVE FUNCTION LENGTH(FUNCTION LOCALE-COMPARE(A1 A2)) TO LE
           DISPLAY "LEN=" LE
           STOP RUN.
