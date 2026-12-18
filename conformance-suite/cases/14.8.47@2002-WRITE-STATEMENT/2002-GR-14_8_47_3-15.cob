      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-15
      *> rules: [2002-GR-14.8.47.3-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR15 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRRETRY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "WRRETRY.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SF-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT SF
           CLOSE SF
           OPEN EXTEND SF
           MOVE "FIRST" TO SF-REC
           WRITE SF-REC RETRY 3 TIMES
           DISPLAY "WRITE " WS-ST
           CLOSE SF
           OPEN INPUT SF
           READ SF
           DISPLAY "READ " WS-ST " " SF-REC
           CLOSE SF
           STOP RUN.
