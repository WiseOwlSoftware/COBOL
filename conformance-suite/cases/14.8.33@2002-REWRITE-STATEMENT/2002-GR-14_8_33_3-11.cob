      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-11
      *> rules: [2002-GR-14.8.33.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.33.3 GR11 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWLOCKF"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               SHARING WITH ALL OTHER
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "RWLOCKF"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       FD  F2.
       01  F2-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAAA" TO F1-REC
           WRITE F1-REC
           MOVE "BBBB" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1 WITH LOCK
           MOVE "XXXX" TO F1-REC
           REWRITE F1-REC
           DISPLAY FS1
           OPEN INPUT F2
           READ F2
           DISPLAY FS2
           DISPLAY F2-REC
           CLOSE F2
           READ F1 WITH LOCK
           MOVE "YYYY" TO F1-REC
           REWRITE F1-REC WITH LOCK
           DISPLAY FS1
           OPEN INPUT F2
           READ F2
           DISPLAY FS2
           READ F2
           DISPLAY FS2
           CLOSE F2
           UNLOCK F1
           CLOSE F1
           STOP RUN.
