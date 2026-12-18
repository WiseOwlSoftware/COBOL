      *>--- conformance-case
      *> id: 2002-GR-13_16_41_3-19
      *> rules: [2002-GR-13.16.41.3-19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.3 GR19 (RECORD clause). An output test: the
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
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS
               DEPENDING ON WS-LEN.
       01  VREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-LEN   PIC 99 VALUE 0.
       01  WS-STAT  PIC XX VALUE SPACES.
       01  WS-CNT   PIC 9 VALUE 0.
       01  WS-EOF   PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE "XYZ" TO VREC
           MOVE 3 TO WS-LEN
           WRITE VREC
           IF WS-STAT (1:1) NOT = "0"
               DISPLAY "SHORT WRITE FAILED"
           ELSE
               DISPLAY "SHORT WRITE OK"
           END-IF
           MOVE "ABCDEFG" TO VREC
           MOVE 7 TO WS-LEN
           WRITE VREC
           IF WS-STAT (1:1) = "0"
               DISPLAY "GOOD WRITE OK"
           ELSE
               DISPLAY "GOOD WRITE FAILED"
           END-IF
           CLOSE VFILE
           OPEN INPUT VFILE
           PERFORM UNTIL WS-EOF = "Y"
               MOVE SPACES TO VREC
               READ VFILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-CNT
                       DISPLAY "REC " VREC (1:WS-LEN)
               END-READ
           END-PERFORM
           CLOSE VFILE
           DISPLAY "COUNT " WS-CNT
           STOP RUN.
