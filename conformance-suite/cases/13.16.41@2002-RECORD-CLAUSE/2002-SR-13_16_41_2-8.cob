      *>--- conformance-case
      *> id: 2002-SR-13_16_41_2-8
      *> rules: [2002-SR-13.16.41.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.2 SR8 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO "RECVAR.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS
               DEPENDING ON WS-LEN.
       01  VREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE "ABCDE" TO VREC
           MOVE 5 TO WS-LEN
           WRITE VREC
           MOVE "0123456789" TO VREC
           MOVE 10 TO WS-LEN
           WRITE VREC
           CLOSE VFILE
           OPEN INPUT VFILE
           MOVE 0 TO WS-LEN
           READ VFILE
           DISPLAY WS-LEN
           DISPLAY VREC (1:WS-LEN)
           MOVE 0 TO WS-LEN
           READ VFILE
           DISPLAY WS-LEN
           DISPLAY VREC (1:WS-LEN)
           CLOSE VFILE
           STOP RUN.
