      *>--- conformance-case
      *> id: 2002-GR-12_3_4_10_3-1
      *> rules: [2002-GR-12.3.4.10.3-2]
      *> accept: [2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.3 GR2 (PADDING CHARACTER clause): "If the
      *> PADDING CHARACTER clause is not applicable to the device
      *> type to which the file is assigned, the creation or
      *> recognition of padding characters shall not occur." The
      *> implementation forms no blocks on any file (docs/conformance
      *> 2002-DOC-B.3-9), so the clause has no effect and the program
      *> reads back what it wrote. GR1 speaks of input operations; no
      *> padding character is ever written or read.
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
