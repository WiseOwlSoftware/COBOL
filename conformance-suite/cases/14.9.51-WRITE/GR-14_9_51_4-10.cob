      *>--- conformance-case
      *> id: GR-14_9_51_4-10
      *> rules: [GR-14.9.51.4-10, 2014-GR-14.9.47.3-8]
      *> accept: {from: 2014}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.4 GR10 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.51.4 GR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKWR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RLFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "RLFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2
               LOCK MODE IS MANUAL
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  K1 PIC 9(4).
       01  K2 PIC 9(4).
       01  S1 PIC XX.
       01  S2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE 1 TO K1
           MOVE "AAAA" TO R1
           WRITE R1
           MOVE 2 TO K1
           MOVE "BBBB" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O SHARING WITH ALL OTHER F1
           MOVE 1 TO K1
           READ F1
           MOVE 3 TO K1
           MOVE "CCCC" TO R1
           WRITE R1
           DISPLAY S1
           OPEN INPUT SHARING WITH ALL OTHER F2
           MOVE 1 TO K2
           READ F2
           DISPLAY S2
           DISPLAY R2
           CLOSE F2
           CLOSE F1
           STOP RUN.
