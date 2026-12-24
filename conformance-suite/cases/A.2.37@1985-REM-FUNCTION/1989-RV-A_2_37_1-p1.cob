      *>--- conformance-case
      *> id: 1989-RV-A_2_37_1-p1
      *> rules: [1989-RV-A.2.37.1-p1]
      *> accept: [85, 2002]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.37.1 p1 (THE REM FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21REM.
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
           COMPUTE R = FUNCTION REM(11 5).
           IF NOT (R = 1)
               DISPLAY "BAD REM1" MOVE 1 TO E.
           COMPUTE R = FUNCTION REM(-11 5).
           IF NOT (R = -1)
               DISPLAY "BAD REM2" MOVE 1 TO E.
           COMPUTE R = FUNCTION REM(7.5 2).
           IF NOT (R = 1.5)
               DISPLAY "BAD REM3" MOVE 1 TO E.
           COMPUTE W = FUNCTION REM(7 2) + 0.
           IF E = 0 DISPLAY "S21REM OK" ELSE DISPLAY "S21REM FAIL".
           STOP RUN.
