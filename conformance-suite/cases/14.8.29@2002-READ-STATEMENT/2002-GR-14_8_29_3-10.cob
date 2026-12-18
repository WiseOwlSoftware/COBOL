      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-10
      *> rules: [2002-GR-14.8.29.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR10 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LKA ASSIGN TO "RLOCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS KA
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS SA.
           SELECT LKB ASSIGN TO "RLOCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KB
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS SB.
       DATA DIVISION.
       FILE SECTION.
       FD  LKA.
       01  LKA-REC PIC X(6).
       FD  LKB.
       01  LKB-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  KA PIC 9(4).
       01  KB PIC 9(4).
       01  SA PIC XX.
       01  SB PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LKA
           MOVE 1 TO KA
           MOVE "REC001" TO LKA-REC
           WRITE LKA-REC
           CLOSE LKA
           OPEN SHARING WITH ALL OTHER I-O LKA
           OPEN SHARING WITH ALL OTHER I-O LKB
           MOVE 1 TO KA
           MOVE 1 TO KB
           READ LKA
           DISPLAY "A1 " SA
           READ LKB WITH LOCK
           DISPLAY "B1 " SB
           UNLOCK LKB RECORDS
           READ LKA WITH LOCK
           DISPLAY "A2 " SA
           READ LKB WITH LOCK
           DISPLAY "B2 " SB
           READ LKA WITH NO LOCK
           DISPLAY "A3 " SA
           READ LKB WITH LOCK
           DISPLAY "B3 " SB
           UNLOCK LKB RECORDS
           CLOSE LKA LKB
           STOP RUN.
