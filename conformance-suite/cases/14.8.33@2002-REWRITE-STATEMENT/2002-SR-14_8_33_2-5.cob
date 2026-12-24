      *>--- conformance-case
      *> id: 2002-SR-14_8_33_2-5
      *> rules: [2002-SR-14.8.33.2-5]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.2 SR5 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWLOCK.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ALPHA" TO F1-REC
           WRITE F1-REC
           MOVE "BETA" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1
           MOVE "GAMMA" TO F1-REC
           REWRITE F1-REC
           DISPLAY "REWRITE STATUS " WS-FS
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "[" F1-REC "]"
           READ F1
           DISPLAY "[" F1-REC "]"
           CLOSE F1
           STOP RUN.
