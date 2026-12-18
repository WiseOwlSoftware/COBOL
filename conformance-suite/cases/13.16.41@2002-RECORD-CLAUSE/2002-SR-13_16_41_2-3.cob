      *>--- conformance-case
      *> id: 2002-SR-13_16_41_2-3
      *> rules: [2002-SR-13.16.41.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.2 SR3 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RECVAR.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS
               DEPENDING ON WS-LEN.
       01 SHORT-REC PIC X(5).
       01 LONG-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 99.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "ABCDE" TO SHORT-REC
           MOVE 5 TO WS-LEN
           WRITE SHORT-REC
           MOVE "0123456789" TO LONG-REC
           MOVE 10 TO WS-LEN
           WRITE LONG-REC
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY WS-LEN " " SHORT-REC
           READ F
           DISPLAY WS-LEN " " LONG-REC
           CLOSE F
           STOP RUN.
