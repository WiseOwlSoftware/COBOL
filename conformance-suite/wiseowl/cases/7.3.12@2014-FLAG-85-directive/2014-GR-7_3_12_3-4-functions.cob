      *>--- conformance-case
      *> id: 2014-GR-7_3_12_3-4-functions
      *> rules: [2014-GR-7.3.12.3-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.12.3 GR4: g) NUMVAL and e) RANDOM written
      *> without the word FUNCTION (§2014:8.4.2.2.2 SR2); k) a
      *> statement that references FUNCTION TRIM, whose value can
      *> be a zero-length item (§2014:8.5.4 item 6, §2014:8.4.2.2,
      *> §2014:15.89.3 RV4); c) a MOVE CORRESPONDING that de-edits
      *> (§2014:14.9.24.3 GR11, GR5); f) a function value of 40
      *> characters moved to a numeric item. The last MOVE sends 5
      *> characters, not more than 31: not flagged.
      *> The program reads its own listing (option listing=on,
      *> <id>.lst) and prints the line number of each warning of
      *> the directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4F85FN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO "2014-GR-7_3_12_3-4-functions.lst".
       DATA DIVISION.
       FILE SECTION.
       FD LST.
       01 ONE-CH PIC X.
       WORKING-STORAGE SECTION.
       01 AT-END PIC X VALUE "N".
       01 N PIC 999 VALUE 0.
       01 L PIC X(132) VALUE SPACES.
       01 X40 PIC X(40) VALUE ZERO.
       01 GE.
          05 F1 PIC Z9 VALUE " 7".
       01 GN.
          05 F1 PIC 99.
       01 NV PIC 9(3)V99.
       01 N2 PIC 99.
       PROCEDURE DIVISION.
       P0.
       >>FLAG-85 NUMVAL
           COMPUTE NV = NUMVAL ("3")
       >>FLAG-85 ALL OFF
       >>FLAG-85 FUNCTION-ARGUMENT
           COMPUTE NV = MAX (RANDOM (3) 2)
       >>FLAG-85 ALL OFF
       >>FLAG-85 ZERO-LENGTH
           DISPLAY "[" FUNCTION TRIM (X40) "]"
       >>FLAG-85 ALL OFF
       >>FLAG-85 DE-EDITING
           MOVE CORRESPONDING GE TO GN
       >>FLAG-85 ALL OFF
       >>FLAG-85 MOVE
           MOVE FUNCTION UPPER-CASE (X40) TO N2
           MOVE X40 (1:5) TO N2
       >>FLAG-85 ALL OFF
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
