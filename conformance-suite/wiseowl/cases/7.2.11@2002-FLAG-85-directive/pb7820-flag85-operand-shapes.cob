      *>--- conformance-case
      *> id: pb7820-flag85-operand-shapes
      *> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7820 - each option of FLAG-85 flags what its rule
      *> names, whatever shape the reference has (2002 7.2.11.3 GR4).
      *> g) NUMVAL and e) RANDOM without the word FUNCTION (8.4.2.2.2
      *> SR2). c) a MOVE CORRESPONDING that de-edits: each pair is a
      *> MOVE (14.8.24.3 GR6). f) a function value of 40 characters,
      *> and 32 characters of an item. d) a dividend that is a
      *> function: a numeric function "has an operational sign" (15.1
      *> item 4). k) a condition-name of a group that can have no
      *> characters (8.5.4 GR1).
      *> Not flagged: a MOVE of 5 characters of a 40-character item,
      *> de-editing's sender when it is reference-modified (it is
      *> alphanumeric, 8.4.2.3.3 GR6), and RANDOM without an argument.
      *> The program reads its own listing (option listing=on) and
      *> prints the line number of each warning of the directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7820A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO
               "pb7820-flag85-operand-shapes.lst".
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
       01 ED PIC Z9 VALUE " 7".
       01 NV PIC 9(3)V99.
       01 N2 PIC 99.
       01 US PIC 9(3) VALUE 7.
       01 Q PIC 9(3).
       01 R PIC 9(3).
       01 ZN PIC 9 VALUE 1.
       01 ZG.
          88 ZG-A VALUE "A".
          05 ZT PIC X OCCURS 0 TO 3 DEPENDING ON ZN.
       PROCEDURE DIVISION.
       P0.
           MOVE "B" TO ZG
       >>FLAG-85 NUMVAL
           COMPUTE NV = NUMVAL ("3")
           COMPUTE NV = NUMVAL-C ("3")
           COMPUTE NV = MAX (1 2)
       >>FLAG-85 ALL OFF
       >>FLAG-85 FUNCTION-ARGUMENT
           COMPUTE NV = MAX (RANDOM (3) 2)
           COMPUTE NV = MAX (RANDOM 2)
       >>FLAG-85 ALL OFF
       >>FLAG-85 DE-EDITING
           MOVE CORRESPONDING GE TO GN
           MOVE ED (2:1) TO N2
       >>FLAG-85 ALL OFF
       >>FLAG-85 MOVE
           MOVE UPPER-CASE (X40) TO N2
           MOVE X40 (1:32) TO N2
           MOVE X40 (1:5) TO N2
       >>FLAG-85 ALL OFF
       >>FLAG-85 DIVIDE
           DIVIDE ABS (US) BY 3 GIVING Q REMAINDER R
           DIVIDE US BY 3 GIVING Q REMAINDER R
       >>FLAG-85 ALL OFF
       >>FLAG-85 ZERO-LENGTH
           IF ZG-A DISPLAY "A" END-IF
           DISPLAY REVERSE (X40 (1:2))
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
