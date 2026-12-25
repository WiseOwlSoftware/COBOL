      *>--- conformance-case
      *> id: 1989-RV-A_2_22_4-2
      *> rules: [1989-RV-A.2.22.4-2]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.22.4 RV2 (THE LOWER-CASE FUNCTION). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995). PAD ends in
      *> three spaces, which belong to the length of the result.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(5) VALUE "HELLO".
       01 PAD PIC X(5) VALUE "AB".
       01 TGT PIC X(5) VALUE SPACES.
       01 N   PIC 99 VALUE ZERO.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE N = FUNCTION LENGTH (FUNCTION LOWER-CASE (SRC)).
           MOVE N TO N-E
           DISPLAY N-E.
           MOVE FUNCTION LOWER-CASE (SRC) TO TGT.
           DISPLAY "[" TGT "]".
           DISPLAY "[" FUNCTION LOWER-CASE (PAD) "]".
           STOP RUN.
