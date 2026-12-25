      *>--- conformance-case
      *> id: 1989-RV-A_2_36_1-T1_2
      *> rules: [1989-RV-A.2.36.1-T1.2, 1989-RV-A.2.36.1-T1.1]
      *> accept: [85, 2002]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.36.1 Table 1 row 2 (THE RANGE FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> RANGE(1 2.5) has an integer first and a later argument that is
      *> not: the function is numeric and gives 1.5. BAD RGN2 is shown
      *> if the type of the function is that of its first argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21RNGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION RANGE(1.5 4 2).
           IF NOT (R = 2.5)
               DISPLAY "BAD RGN1" MOVE 1 TO E.
           COMPUTE W = FUNCTION RANGE(1.5 4) + 0.
           COMPUTE R = FUNCTION RANGE(1 2.5).
           IF NOT (R = 1.5)
               DISPLAY "BAD RGN2" MOVE 1 TO E.
           IF E = 0 DISPLAY "S21RNGN OK" ELSE DISPLAY "S21RNGN FAIL".
           STOP RUN.
