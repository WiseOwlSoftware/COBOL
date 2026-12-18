      *>--- conformance-case
      *> id: 2002-SR-13_16_41_2-1
      *> rules: [2002-SR-13.16.41.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.2 SR1 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECCL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RECCLF1"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD CONTAINS 20 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  WS-FS  PIC XX.
       01  WS-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           DISPLAY WS-FS
           CLOSE F1
           OPEN INPUT F1
           READ F1 INTO WS-REC
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "RECORD"
           END-READ
           DISPLAY WS-FS
           CLOSE F1
           STOP RUN.
