      *>--- conformance-case
      *> id: default_rounded_in_every_arithmetic_statement
      *> rules: [GR-11.9.6.3-1, 2014-GR-11.9.5.2-1]
      *> accept: {from: 2014}
      *> requires: [A.3-9]
      *> source-format: fixed
      *>---
      *> §2023:11.9.6.3 GR1 (§2014:11.9.5.2 GR1): "The DEFAULT
      *> ROUNDED clause specifies the type of rounding that applies
      *> to any explicit ROUNDED phrase that does not include an
      *> explicit MODE phrase." Each result is 2.5, which
      *> NEAREST-EVEN rounds to 2. B is the second resultant of each
      *> statement.
      *> Fails if the clause governs the COMPUTE statement alone or
      *> the first resultant alone: NEAREST-AWAY-FROM-ZERO, the mode
      *> without the clause, gives 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108RD.
       OPTIONS.
           DEFAULT ROUNDED MODE IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9.
       01  B PIC 9.
       01  A-E PIC 9.9.
       01  B-E PIC 9.9.
       01  LEG PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ADD" TO LEG
           ADD 1.2 1.3 GIVING A ROUNDED B ROUNDED
           PERFORM SHOW-P
           MOVE "SUBTRACT" TO LEG
           SUBTRACT 1.0 FROM 3.5 GIVING A ROUNDED B ROUNDED
           PERFORM SHOW-P
           MOVE "MULTIPLY" TO LEG
           MULTIPLY 0.5 BY 5 GIVING A ROUNDED B ROUNDED
           PERFORM SHOW-P
           MOVE "DIVIDE" TO LEG
           DIVIDE 5 BY 2 GIVING A ROUNDED B ROUNDED
           PERFORM SHOW-P
           MOVE "COMPUTE" TO LEG
           COMPUTE A ROUNDED B ROUNDED = 5 / 2
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           MOVE A TO A-E
           MOVE B TO B-E
           DISPLAY LEG A-E " " B-E
           MOVE 0 TO A B.
