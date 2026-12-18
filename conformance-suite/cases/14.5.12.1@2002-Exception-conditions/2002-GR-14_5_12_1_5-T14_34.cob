      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_34
      *> rules: [2002-GR-14.5.12.1.5-T14.34]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 34 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECREC5X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKT.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "LOCKT.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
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
           MOVE "RECORD-ONE" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O F1
           OPEN I-O F2
           MOVE 1 TO K1
           READ F1 WITH LOCK
           DISPLAY "S1=" S1
           MOVE 1 TO K2
           READ F2
           IF FUNCTION EXCEPTION-STATUS = "EC-I-O-RECORD-OPERATION"
               DISPLAY "RECORD-OPERATION"
           END-IF
           DISPLAY "S2 CLASS=" S2(1:1)
           DISPLAY "CONTINUED"
           CLOSE F2
           CLOSE F1
           STOP RUN.
