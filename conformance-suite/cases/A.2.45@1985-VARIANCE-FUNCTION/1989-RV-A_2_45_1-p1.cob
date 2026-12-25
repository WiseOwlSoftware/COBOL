      *>--- conformance-case
      *> id: 1989-RV-A_2_45_1-p1
      *> rules: [1989-RV-A.2.45.1-p1]
      *> accept: [85, 2002]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.45.1 p1 (THE VARIANCE FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> The function returns an approximation (§1989:A.2.45.4 RV1), so
      *> R is ROUNDED: 3.9999999999 stored without it is 3.999999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21VAR.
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
           COMPUTE R ROUNDED = FUNCTION VARIANCE(2 4 4 4 5 5 7 9).
           IF NOT (R = 4)
               DISPLAY "BAD VAR1" MOVE 1 TO E.
           COMPUTE R ROUNDED = FUNCTION VARIANCE(1 2).
           IF NOT (R = 0.25)
               DISPLAY "BAD VAR2" MOVE 1 TO E.
           COMPUTE W = FUNCTION VARIANCE(1 3) + 0.
           IF E = 0 DISPLAY "S21VAR OK" ELSE DISPLAY "S21VAR FAIL".
           STOP RUN.
