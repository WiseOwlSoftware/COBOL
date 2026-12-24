      *>--- conformance-case
      *> id: 2014-GR-13_18_34_3-7
      *> rules: [2014-GR-13.18.34.3-7]
      *> accept: [2014]
      *> requires: [2014-A.3-31, 2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.34.3 GR7 (LINAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-EOP-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCPAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "lcpage.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS PG-SIZE LINES.
       01  P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  PG-SIZE PIC 99 VALUE 5.
       01  LC-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-OVF SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-EOP-OVERFLOW.
       D-P.
           MOVE LINAGE-COUNTER TO LC-E
           DISPLAY "OVERFLOW LC=" LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           OPEN OUTPUT LPF
           MOVE LINAGE-COUNTER TO LC-E
           DISPLAY "OPEN LC=" LC-E
           MOVE "AAA" TO P-REC
           WRITE P-REC AFTER ADVANCING 3 LINES
           MOVE LINAGE-COUNTER TO LC-E
           DISPLAY "AFTER 3 LC=" LC-E
           MOVE "BBB" TO P-REC
           WRITE P-REC AFTER ADVANCING PAGE
           MOVE LINAGE-COUNTER TO LC-E
           DISPLAY "PAGE LC=" LC-E
           MOVE "CCC" TO P-REC
           WRITE P-REC BEFORE ADVANCING 2 LINES
           MOVE LINAGE-COUNTER TO LC-E
           DISPLAY "BEFORE 2 LC=" LC-E
           CLOSE LPF
           OPEN OUTPUT LPF
           MOVE LINAGE-COUNTER TO LC-E
           DISPLAY "REOPEN LC=" LC-E
           CLOSE LPF
           STOP RUN.
