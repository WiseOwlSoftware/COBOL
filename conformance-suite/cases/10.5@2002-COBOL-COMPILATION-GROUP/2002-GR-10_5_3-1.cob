      *>--- conformance-case
      *> id: 2002-GR-10_5_3-1
      *> rules: [2002-GR-10.5.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.5.3 GR1 (COBOL compilation group). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> program DISPLAYs W-OUT, an unedited numeric item (PIC 9(3));
      *> its device form is the implementor's (14.8.10 GR). Move it to
      *> an alphanumeric item before DISPLAY; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN  PIC 9(3).
       01 ARG-OUT PIC 9(3).
       PROCEDURE DIVISION USING ARG-IN RETURNING ARG-OUT.
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN  PIC 9(3).
       01 ARG-OUT PIC 9(3).
       PROCEDURE DIVISION USING ARG-IN RETURNING ARG-OUT.
           COMPUTE ARG-OUT = ARG-IN * 2
           GOBACK.
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-IN  PIC 9(3) VALUE 21.
       01 W-OUT PIC 9(3) VALUE ZERO.
       01 W-TXT PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE DOUBLER(W-IN) TO W-OUT
           MOVE W-OUT TO W-TXT
           DISPLAY W-TXT
           STOP RUN.
       END PROGRAM MAINPROG.
