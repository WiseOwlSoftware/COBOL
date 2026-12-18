      *>--- conformance-case
      *> id: 2002-GR-12_3_4_10_3-5
      *> rules: [2002-GR-12.3.4.10.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.10.3 GR5 (PADDING CHARACTER clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Absent PADDING CHARACTER, which
      *> padding value does the implementor define, and is padding
      *> observable in any portable 2002 program (e.g., via READ of a
      *> sequential file) at all? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADDEF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "PADTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "ALPHA     " TO SEQ-REC
           WRITE SEQ-REC
           MOVE "BETA-12345" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ SEQ-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY "REC=" SEQ-REC "|"
               END-READ
           END-PERFORM
           CLOSE SEQ-FILE
           DISPLAY "DONE"
           STOP RUN.
