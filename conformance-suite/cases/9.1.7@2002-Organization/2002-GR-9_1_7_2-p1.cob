      *>--- conformance-case
      *> id: 2002-GR-9_1_7_2-p1
      *> rules: [2002-GR-9.1.7.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.7.2 p1 (Organization). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELORG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELFILE ASSIGN TO "RELF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RELFILE.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RELFILE
           MOVE 3 TO WS-KEY
           MOVE "BBBBB" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "WRITE ERR 3"
           END-WRITE
           MOVE 1 TO WS-KEY
           MOVE "AAAAA" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "WRITE ERR 1"
           END-WRITE
           MOVE 5 TO WS-KEY
           MOVE "CCCCC" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "WRITE ERR 5"
           END-WRITE
           CLOSE RELFILE
           OPEN INPUT RELFILE
           MOVE 5 TO WS-KEY
           PERFORM READ-ONE
           MOVE 1 TO WS-KEY
           PERFORM READ-ONE
           MOVE 2 TO WS-KEY
           PERFORM READ-ONE
           MOVE 3 TO WS-KEY
           PERFORM READ-ONE
           CLOSE RELFILE
           STOP RUN.
       READ-ONE.
           READ RELFILE
               INVALID KEY DISPLAY "KEY " WS-KEY " NONE"
               NOT INVALID KEY DISPLAY "KEY " WS-KEY " " REL-REC
           END-READ.
