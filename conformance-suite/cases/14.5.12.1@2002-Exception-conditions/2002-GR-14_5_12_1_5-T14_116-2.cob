      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_116-2
      *> rules: [2002-GR-14.5.12.1.5-T14.116,
      *>    2014-GR-14.6.12.1.5-T14.127]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 116 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-STORAGE-NOT-AVAIL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NA SECTION.
           USE AFTER EXCEPTION CONDITION EC-STORAGE-NOT-AVAIL.
       NA-P.
           DISPLAY "NOT AVAILABLE".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           ALLOCATE 99999999999999 CHARACTERS RETURNING PTR
           IF PTR = NULL
              DISPLAY "PTR NULL"
           END-IF
           DISPLAY "AFTER"
           STOP RUN.
