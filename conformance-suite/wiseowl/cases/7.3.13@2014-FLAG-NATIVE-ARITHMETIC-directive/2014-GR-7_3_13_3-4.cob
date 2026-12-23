      *>--- conformance-case
      *> id: 2014-GR-7_3_13_3-4
      *> rules: [2014-GR-7.3.13.3-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.13.3 GR4: "If native arithmetic is in effect, no
      *> flagging of native arithmetic occurs". The same ADD in the
      *> second program, under standard arithmetic, is flagged.
      *> The program reads its own listing (option listing=on,
      *> <id>.lst) and prints the line number of each warning of
      *> the directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4FNANAT.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO "2014-GR-7_3_13_3-4.lst".
       DATA DIVISION.
       FILE SECTION.
       FD LST.
       01 ONE-CH PIC X.
       WORKING-STORAGE SECTION.
       01 AT-END PIC X VALUE "N".
       01 N PIC 999 VALUE 0.
       01 L PIC X(132) VALUE SPACES.
       01 B USAGE BINARY-LONG VALUE 7.
       01 R PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       >>FLAG-NATIVE-ARITHMETIC ON
           ADD B TO R
           OPEN INPUT LST
           PERFORM UNTIL AT-END = "Y"
               READ LST
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       IF ONE-CH = X"0A"
                           IF L (9:17) = "warning COBOL7391"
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
       END PROGRAM S4FNANAT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4FNANATB.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE BINARY-LONG VALUE 7.
       01 R PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           ADD B TO R
           CONTINUE.
       END PROGRAM S4FNANATB.
