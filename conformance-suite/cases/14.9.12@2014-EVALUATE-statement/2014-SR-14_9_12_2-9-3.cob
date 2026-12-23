      *>--- conformance-case
      *> id: 2014-SR-14_9_12_2-9-3
      *> rules: [2014-SR-14.9.12.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.12.2 SR9 (EVALUATE statement). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2107 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S51G3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(3) VALUE "BBB".
       01 V.
          05 VA PIC X(3) VALUE "AAA".
          05 VD PIC X DYNAMIC LENGTH.
       01 F PIC X(3) VALUE "ZZZ".
       01 T.
          05 TE PIC X OCCURS DYNAMIC.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE S
             WHEN T THRU F DISPLAY "IN"
             WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
