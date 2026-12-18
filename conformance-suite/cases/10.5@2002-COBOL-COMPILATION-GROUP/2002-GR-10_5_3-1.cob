      *>--- conformance-case
      *> id: 2002-GR-10_5_3-1
      *> rules: [2002-GR-10.5.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.5.3 GR1 (COBOL compilation group). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Can a program accepted and run under the 2002 standard
      *> ever produce output that depends on repository information
      *> generated from a prototype rather than from the definition
      *> itself? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       01 W-OUT PIC 9(3).
       PROCEDURE DIVISION.
           MOVE DOUBLER(W-IN) TO W-OUT
           DISPLAY W-OUT
           STOP RUN.
       END PROGRAM MAINPROG.
