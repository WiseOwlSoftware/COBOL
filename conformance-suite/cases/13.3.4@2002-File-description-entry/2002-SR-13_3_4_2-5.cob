      *>--- conformance-case
      *> id: 2002-SR-13_3_4_2-5
      *> rules: [2002-SR-13.3.4.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.3.4.2 SR5 (File description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO "VARFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           FORMAT CHARACTER DATA
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON WS-LEN.
       01  VREC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE 5 TO WS-LEN
           MOVE "HELLO" TO VREC
           WRITE VREC
           MOVE 3 TO WS-LEN
           MOVE "ABC" TO VREC
           WRITE VREC
           CLOSE VFILE
           OPEN INPUT VFILE
           MOVE 0 TO WS-LEN
           READ VFILE
           DISPLAY WS-LEN " " VREC(1:WS-LEN)
           MOVE 0 TO WS-LEN
           READ VFILE
           DISPLAY WS-LEN " " VREC(1:WS-LEN)
           CLOSE VFILE
           STOP RUN.
