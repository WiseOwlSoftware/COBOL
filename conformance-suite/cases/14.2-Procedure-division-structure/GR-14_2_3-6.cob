      *>--- conformance-case
      *> id: GR-14_2_3-6
      *> rules: [GR-14.2.3-6, 2014-GR-14.2.3-6, 2002-GR-14.1.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.3 GR6 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(3).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 2
           GOBACK.
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 21.
       01 B PIC 9(4).
       01  B-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLER(A) TO B
           MOVE B TO B-E
           DISPLAY B-E
           STOP RUN.
       END PROGRAM MAINP.
