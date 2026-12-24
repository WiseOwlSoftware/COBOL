      *>--- conformance-case
      *> id: 2002-GR-15_2-p3
      *> rules: [2002-GR-15.2-p3, 2014-GR-15.3-p5]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:15.2 p3 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9 VALUE 0.
       01 Y PIC 9V99 VALUE 0.
       01 S PIC X(20) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ARG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       ARG-ERR-P.
           MOVE FUNCTION EXCEPTION-STATUS TO S
           DISPLAY S
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE -4 TO X
           COMPUTE Y = FUNCTION SQRT(X)
           DISPLAY "DONE"
           STOP RUN.
