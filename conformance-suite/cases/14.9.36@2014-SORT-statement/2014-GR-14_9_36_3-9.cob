      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-9
      *> rules: [2014-GR-14.9.36.3-9, 2002-GR-14.8.36.3-8,
      *>    GR-14.9.40.4-9]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.3 GR9 (SORT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SORT-MERGE-FILE-OPEN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR9U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT U ASSIGN TO "U.DAT".
           SELECT G ASSIGN TO "G.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X.
          05 SN PIC X.
       FD U.
       01 UR PIC XX.
       FD G.
       01 GR PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-SORT-MERGE-FILE-OPEN.
       D1-P.
           DISPLAY "CAUGHT"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT U. MOVE "A1" TO UR. WRITE UR. CLOSE U.
           OPEN INPUT U.
           DISPLAY "BEFORE".
           SORT SW ASCENDING KEY SK USING U GIVING G.
           DISPLAY "AFTER".
           STOP RUN.
