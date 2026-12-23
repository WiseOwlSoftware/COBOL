      *>--- conformance-case
      *> id: 2014-SR-7_3_13_2-1
      *> rules: [2014-SR-7.3.13.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.13.2 SR1: "only between clauses in divisions
      *> other than the procedure division and only between
      *> statements in the procedure division". Inside a VALUE
      *> clause and inside a MOVE statement the directive is warned
      *> (COBOL2344); between clauses, entries and statements it is
      *> not.
      *> The program reads its own listing (option listing=on,
      *> <id>.lst) and prints the line number of each warning of
      *> the directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4PLNA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO "2014-SR-7_3_13_2-1.lst".
       DATA DIVISION.
       FILE SECTION.
       FD LST.
       01 ONE-CH PIC X.
       WORKING-STORAGE SECTION.
       01 AT-END PIC X VALUE "N".
       01 N PIC 999 VALUE 0.
       01 L PIC X(132) VALUE SPACES.
       01 A PIC 99
       >>FLAG-NATIVE-ARITHMETIC OFF
           VALUE 1.
       >>FLAG-NATIVE-ARITHMETIC OFF
       01 B PIC 99 VALUE
       >>FLAG-NATIVE-ARITHMETIC OFF
           2.
       PROCEDURE DIVISION.
       >>FLAG-NATIVE-ARITHMETIC OFF
           MOVE A
       >>FLAG-NATIVE-ARITHMETIC OFF
             TO B
       >>FLAG-NATIVE-ARITHMETIC OFF
           DISPLAY "X"
           OPEN INPUT LST
           PERFORM UNTIL AT-END = "Y"
               READ LST
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       IF ONE-CH = X"0A"
                           IF L (9:17) = "warning COBOL2344"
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
