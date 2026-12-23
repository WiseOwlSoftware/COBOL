      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-3
      *> rules: [2014-GR-14.9.36.3-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.3 GR3 (SORT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR3W.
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
       MAIN.
           OPEN OUTPUT U.
           MOVE "B1" TO UR. WRITE UR.
           MOVE "A3" TO UR. WRITE UR.
           MOVE "B2" TO UR. WRITE UR.
           MOVE "A1" TO UR. WRITE UR.
           MOVE "A2" TO UR. WRITE UR.
           CLOSE U.
           SORT SW ASCENDING KEY SK DUPLICATES IN ORDER
               USING U GIVING G.
           OPEN INPUT G.
           PERFORM 5 TIMES
               READ G AT END CONTINUE
                   NOT AT END DISPLAY GR
               END-READ
           END-PERFORM.
           CLOSE G.
           STOP RUN.
