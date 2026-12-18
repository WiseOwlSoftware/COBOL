      *>--- conformance-case
      *> id: 2002-SR-13_16_41_2-4
      *> rules: [2002-SR-13.16.41.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.2 SR4 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO "VARFILE"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON WS-LEN.
       01  VREC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE "ABCDEFGHIJKLMNOPQRST" TO VREC
           MOVE 8 TO WS-LEN
           WRITE VREC
           CLOSE VFILE
           MOVE 0 TO WS-LEN
           MOVE SPACES TO VREC
           OPEN INPUT VFILE
           READ VFILE
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY WS-LEN
           DISPLAY VREC(1:8)
           CLOSE VFILE
           STOP RUN.
