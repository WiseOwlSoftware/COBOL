      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-19
      *> rules: [2002-GR-14.8.47.3-19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR19 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: What standard-defined means, if any, lets a 2002
      *> program establish the externally-defined boundaries of a
      *> sequential physical file so that a WRITE portably exceeds them
      *> and yields '34'? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRT34.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "WRT34DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       01  WS-CNT  PIC 9 VALUE 0.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           DISPLAY "OPEN " WS-STAT
           MOVE "RECORD-ONE" TO OUT-REC
           WRITE OUT-REC
           DISPLAY "WRITE1 " WS-STAT
           MOVE "RECORD-TWO" TO OUT-REC
           WRITE OUT-REC
           DISPLAY "WRITE2 " WS-STAT
           CLOSE OUT-FILE
           DISPLAY "CLOSE " WS-STAT
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END ADD 1 TO WS-CNT
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           DISPLAY "COUNT " WS-CNT
           STOP RUN.
