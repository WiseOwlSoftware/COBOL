      *>--- conformance-case
      *> id: 2002-SR-12_3_4_2-1
      *> rules: [2002-SR-12.3.4.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.2 SR1 (File control entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT
               ACCESS MODE IS SEQUENTIAL
               ASSIGN TO "ORDTEST.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT OUT-FILE
           MOVE "HELLO" TO OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT OUT-FILE
           READ OUT-FILE
           DISPLAY WS-STAT
           DISPLAY OUT-REC(1:5)
           CLOSE OUT-FILE
           STOP RUN.
