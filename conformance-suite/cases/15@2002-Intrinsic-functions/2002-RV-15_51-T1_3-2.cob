      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_3-2
      *> rules: [2002-RV-15.51-T1.3, 2014-RV-15.59-T1.3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51 Table 1 row 3 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINIDX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "XYZW".
          05 E PIC X OCCURS 4 INDEXED BY X1.
       01 IX1 USAGE INDEX.
       01 IX2 USAGE INDEX.
       01 IX3 USAGE INDEX.
       PROCEDURE DIVISION.
           SET X1 TO 4.
           SET IX1 TO X1.
           SET X1 TO 2.
           SET IX2 TO X1.
           SET IX3 TO FUNCTION MIN(IX1 IX2).
           SET X1 TO IX3.
           DISPLAY E(X1).
           SET IX3 TO FUNCTION MIN(IX2 IX1).
           SET X1 TO IX3.
           DISPLAY E(X1).
           STOP RUN.
