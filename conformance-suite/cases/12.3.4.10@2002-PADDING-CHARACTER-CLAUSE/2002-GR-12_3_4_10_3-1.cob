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
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR1: during input operations, a logical
      *> record that consists solely of padding characters shall be
      *> ignored. GR2 lifts this when the clause is not applicable to
      *> the device type; what the text leaves to the implementor, which
      *> this test does not show: GR2: 'If the PADDING CHARACTER clause
      *> is not applicable to the device type to which the file is
      *> assigned, the creation or recognition of padding characters
      *> shall not occur.' Whether '***' is skipped depends on the
      *> device (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-9); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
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
       01  WS-COUNT-ED         PIC 9.
       01  WS-COUNT-ED-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PAD-FILE
           MOVE "AAA" TO PAD-REC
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
           MOVE WS-COUNT TO WS-COUNT-ED
           MOVE WS-COUNT-ED TO WS-COUNT-ED-E
           DISPLAY "COUNT " WS-COUNT-ED-E
           STOP RUN.
