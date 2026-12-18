      *>--- conformance-case
      *> id: 2002-GR-14_5_10-3
      *> rules: [2002-GR-14.5.10-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.10 GR3 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does the 2002 text give any observable effect of releasing
      *> unfreed ALLOCATE storage at run-unit termination by which a
      *> conforming program could witness this rule? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BX PIC X(5) BASED.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           ALLOCATE BX RETURNING P
           MOVE "HELLO" TO BX
           DISPLAY BX
           IF P NOT = NULL
               DISPLAY "ALLOCATED"
           END-IF
           STOP RUN.
