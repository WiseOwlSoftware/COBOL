      *>--- conformance-case
      *> id: 2014-GR-8_8_4_1_1_12-p1
      *> rules: [2014-GR-8.8.4.1.1.12-p1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1.12 p1 (Relation conditions). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTREQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(2) VALUE "AB".
          05 B PIC X(2) VALUE "CD".
       01 R REDEFINES G PIC X(4).
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 PP1 USAGE PROGRAM-POINTER.
       01 PP2 USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P1 TO ADDRESS OF G
           SET P2 TO ADDRESS OF A
           IF P1 = P2 DISPLAY "GRP-CHILD T" ELSE DISPLAY "GRP-CHILD F".
           SET P2 TO ADDRESS OF R
           IF P1 = P2 DISPLAY "REDEF T" ELSE DISPLAY "REDEF F".
           SET P2 TO ADDRESS OF B
           IF P1 = P2 DISPLAY "OTHER T" ELSE DISPLAY "OTHER F".
           SET PP1 TO ADDRESS OF PROGRAM "PTRONE"
           SET PP2 TO ADDRESS OF PROGRAM "PTRONE"
           IF PP1 = PP2 DISPLAY "PGM-SAME T" ELSE DISPLAY "PGM-SAME F".
           SET PP2 TO ADDRESS OF PROGRAM "PTRTWO"
           IF PP1 = PP2 DISPLAY "PGM-DIFF T" ELSE DISPLAY "PGM-DIFF F".
           STOP RUN.
       END PROGRAM PTREQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRONE.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PTRONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRTWO.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PTRTWO.
