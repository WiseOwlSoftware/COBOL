      *>--- conformance-case
      *> id: GR-9_1_16-p5
      *> rules: [GR-9.1.16-p5]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:9.1.16 (Files). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 2023 hand audit of the API drafts (corrected
      *> against the 2023 text, §2023:9.1.16 p5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * RECORD LOCKS ARE RELEASED BY CLOSE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKCLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKTST"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               LOCK MODE IS MANUAL
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "LOCKTST"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2
               LOCK MODE IS MANUAL
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       FD  F2.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  K1 PIC 9(4).
       01  K2 PIC 9(4).
       01  S1 PIC XX.
       01  S2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE 1 TO K1
           MOVE "ALPHA" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O SHARING WITH ALL OTHER F1
           MOVE 1 TO K1
           READ F1 WITH LOCK
           DISPLAY "F1 READ " S1
           CLOSE F1
           OPEN I-O SHARING WITH ALL OTHER F2
           MOVE 1 TO K2
           READ F2 WITH LOCK
           DISPLAY "F2 READ " S2
           DISPLAY "DATA " R2
           CLOSE F2
           STOP RUN.
