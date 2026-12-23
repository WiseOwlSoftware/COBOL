      *>--- conformance-case
      *> id: 2014-GR-7_3_11_3-3-bare-off
      *> rules: [2014-GR-7.3.11.3-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.11.3 GR3: "If OFF is specified, flagging for the
      *> selected option or options is disabled". OFF alone selects
      *> ALL (§2014:7.3.11.1), so only the first CLOSE is flagged.
      *> The program reads its own listing (option listing=on,
      *> <id>.lst) and prints the line number of each warning of
      *> the directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4F02B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO "2014-GR-7_3_11_3-3-bare-off.lst".
           SELECT F ASSIGN TO "f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD LST.
       01 ONE-CH PIC X.
       FD F.
       01 FR PIC X(5).
       WORKING-STORAGE SECTION.
       01 AT-END PIC X VALUE "N".
       01 N PIC 999 VALUE 0.
       01 L PIC X(132) VALUE SPACES.
       PROCEDURE DIVISION.
       P0.
           GO TO P2.
       P1.
       >>FLAG-02 ALL ON
           CLOSE F WITH NO REWIND.
       >>FLAG-02 OFF
           CLOSE F WITH NO REWIND.
       P2.
           OPEN INPUT LST
           PERFORM UNTIL AT-END = "Y"
               READ LST
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       IF ONE-CH = X"0A"
                           IF L (9:17) = "warning COBOL1620"
                               DISPLAY L (1:6)
                           END-IF
                           MOVE SPACES TO L
                           MOVE 0 TO N
                       ELSE
                           IF N < 132
                               ADD 1 TO N
                               MOVE ONE-CH TO L (N:1)
                           END-IF
                       END-IF
               END-READ
           END-PERFORM
           CLOSE LST
           STOP RUN.
