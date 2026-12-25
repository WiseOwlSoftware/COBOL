      *>--- conformance-case
      *> id: SR-14_2_2-3
      *> rules: [SR-14.2.2-3, 2014-SR-14.2.2-10, 2014-SR-14.2.2-3,
      *>    SR-14.2.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR3 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLE-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END FUNCTION DOUBLE-IT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLE-IT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 21.
       01 Y PIC 9(4).
       01  Y-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE DOUBLE-IT(X) TO Y
           MOVE Y TO Y-E
           DISPLAY Y-E
           STOP RUN.
       END PROGRAM MAINPROG.
