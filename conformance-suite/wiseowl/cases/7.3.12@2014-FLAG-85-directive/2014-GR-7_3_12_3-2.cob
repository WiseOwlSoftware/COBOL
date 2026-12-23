      *>--- conformance-case
      *> id: 2014-GR-7_3_12_3-2
      *> rules: [2014-GR-7.3.12.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.12.3 GR2: ON, written or implied, holds "until
      *> the end of the compilation group is reached", until all
      *> options are turned off, or until that option is.
      *> The program reads its own listing (option listing=on,
      *> <id>.lst) and prints the line number of each warning of
      *> the directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4F85ON.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO "2014-GR-7_3_12_3-2.lst".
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
       >>FLAG-85 DIVIDE ON
           DIVIDE DA BY DB GIVING DQ REMAINDER DR
           COMPUTE NV = FUNCTION NUMVAL ("12")
       >>FLAG-85 NUMVAL
           DIVIDE DA BY DB GIVING DQ REMAINDER DR
           COMPUTE NV = FUNCTION NUMVAL ("12")
       >>FLAG-85 DIVIDE OFF
           DIVIDE DA BY DB GIVING DQ REMAINDER DR
           COMPUTE NV = FUNCTION NUMVAL ("12")
       >>FLAG-85 ALL OFF
           DIVIDE DA BY DB GIVING DQ REMAINDER DR
           COMPUTE NV = FUNCTION NUMVAL ("12")
       >>FLAG-85 ALL ON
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
       END PROGRAM S4F85ON.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4F85ONB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DA PIC S99 VALUE 7.
       01 DB PIC S99 VALUE 2.
       01 DQ PIC 99.
       01 DR PIC 99.
       01 NV PIC 999.
       PROCEDURE DIVISION.
           DIVIDE DA BY DB GIVING DQ REMAINDER DR
           COMPUTE NV = FUNCTION NUMVAL ("12")
           CONTINUE.
       END PROGRAM S4F85ONB.
