      *>--- conformance-case
      *> id: 2002-GR-12_3_4_10_3-1
      *> rules: [2002-GR-12.3.4.10.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.10.3 GR1 (PADDING CHARACTER clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADCHR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PAD-FILE ASSIGN TO "PADTEST"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS "*"
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PAD-FILE
           BLOCK CONTAINS 4 RECORDS.
       01  PAD-REC             PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT             PIC XX.
       01  WS-EOF              PIC X VALUE "N".
       01  WS-COUNT            PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PAD-FILE
           MOVE "AAA" TO PAD-REC
           WRITE PAD-REC
           MOVE "***" TO PAD-REC
           WRITE PAD-REC
           MOVE "BBB" TO PAD-REC
           WRITE PAD-REC
           CLOSE PAD-FILE
           OPEN INPUT PAD-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ PAD-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-COUNT
                       DISPLAY "REC " PAD-REC
               END-READ
           END-PERFORM
           CLOSE PAD-FILE
           DISPLAY "COUNT " WS-COUNT
           STOP RUN.
