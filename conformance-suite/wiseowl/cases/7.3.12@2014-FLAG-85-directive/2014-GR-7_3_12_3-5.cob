      *>--- conformance-case
      *> id: 2014-GR-7_3_12_3-5
      *> rules: [2014-GR-7.3.12.3-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.12.3 GR5: "If the FLAG-85 directive is not
      *> specified, the default for all options is off": nothing is
      *> flagged before the directive, and an option it does not
      *> name stays off.
      *> The program reads its own listing (option listing=on,
      *> <id>.lst) and prints the line number of each warning of
      *> the directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4F85DEF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO "2014-GR-7_3_12_3-5.lst".
       DATA DIVISION.
       FILE SECTION.
       FD LST.
       01 ONE-CH PIC X.
       WORKING-STORAGE SECTION.
       01 AT-END PIC X VALUE "N".
       01 N PIC 999 VALUE 0.
       01 L PIC X(132) VALUE SPACES.
       01 DA PIC S99 VALUE 7.
       01 DB PIC S99 VALUE 2.
       01 DQ PIC 99.
       01 DR PIC 99.
       01 NV PIC 999.
       PROCEDURE DIVISION.
           DIVIDE DA BY DB GIVING DQ REMAINDER DR
           COMPUTE NV = FUNCTION NUMVAL ("12")
       >>FLAG-85 NUMVAL ON
           DIVIDE DA BY DB GIVING DQ REMAINDER DR
           COMPUTE NV = FUNCTION NUMVAL ("12")
           OPEN INPUT LST
           PERFORM UNTIL AT-END = "Y"
               READ LST
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       IF ONE-CH = X"0A"
                           IF L (9:17) = "warning COBOL7390"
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
