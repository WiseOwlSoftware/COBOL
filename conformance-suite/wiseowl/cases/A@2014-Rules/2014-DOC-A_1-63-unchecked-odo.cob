      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-odo
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-ODO, OCCURS 1 TO 3. The size of the group follows the
      *>   limited count: 4 characters for 5, 1 for -2. A subscript past
      *>   the current count and inside the maximum reaches that
      *>   occurrence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63B2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9 VALUE 3.
       01 TG.
          05 H PIC X VALUE "h".
          05 TE PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       01 X6 PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "hABC" TO TG.
           MOVE 5 TO N.
           MOVE TG TO X6.
           DISPLAY "5 [" X6 "] " FUNCTION LENGTH (TG).
           MOVE -2 TO N.
           MOVE TG TO X6.
           DISPLAY "-2 [" X6 "] " FUNCTION LENGTH (TG).
           MOVE "Q" TO TE (2).
           DISPLAY "PAST THE COUNT [" TE (2) "]".
           MOVE 3 TO N.
           DISPLAY "3 [" TG "]".
           STOP RUN.
