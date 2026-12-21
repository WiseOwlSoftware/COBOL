      *>--- conformance-case
      *> id: GR-14_9_27_4-20
      *> rules: [GR-14.9.27.4-20]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.27.4 GR20 (OPEN statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENMULTI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "OPMFA.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-SA.
           SELECT FB ASSIGN TO "OPMFB.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-SB.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 RA PIC X(5).
       FD FB.
       01 RB PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-SA PIC XX.
       01 WS-SB PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA FB
           DISPLAY "OPEN-OUT " WS-SA " " WS-SB
           MOVE "AAAAA" TO RA
           WRITE RA
           MOVE "BBBBB" TO RB
           WRITE RB
           DISPLAY "WRITE " WS-SA " " WS-SB
           CLOSE FA FB
           OPEN INPUT FA FB
           DISPLAY "OPEN-IN " WS-SA " " WS-SB
           READ FA
           READ FB
           DISPLAY "READ " WS-SA " " WS-SB
           DISPLAY RA " " RB
           CLOSE FA FB
           STOP RUN.
