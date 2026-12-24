      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_115-2
      *> rules: [2002-GR-14.5.12.1.5-T14.115,
      *>    2014-GR-14.6.12.1.5-T14.126]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 115 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-STORAGE-NOT-ALLOC CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECNOTAL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NOT-ALLOC SECTION.
           USE AFTER EXCEPTION CONDITION EC-STORAGE-NOT-ALLOC.
       NA-P.
           DISPLAY "NOT ALLOCATED".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-P.
           ALLOCATE 10 CHARACTERS RETURNING P1
           SET P2 TO P1
           FREE P1
           DISPLAY "FREED"
           FREE P2
           DISPLAY "AFTER"
           STOP RUN.
