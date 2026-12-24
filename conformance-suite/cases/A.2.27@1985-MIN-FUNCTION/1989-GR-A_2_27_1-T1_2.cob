      *>--- conformance-case
      *> id: 1989-GR-A_2_27_1-T1_2
      *> rules: [1989-GR-A.2.27.1-T1.2, 1989-GR-A.2.27.1-p1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION MIN) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION MIN compares
      *> "according to the rules for simple conditions" (§1989:A.2.27.4
      *> RV1). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.27.1 Table 1 row 2; §1989:A.2.27.1 p1 (THE MIN
      *> FUNCTION). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-21.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21MINX.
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
           MOVE FUNCTION MIN("ZEBRA" "APE" "MANGO") TO X.
           IF NOT (X = "APE")
               DISPLAY "BAD MINX1" MOVE 1 TO E.
           MOVE FUNCTION MIN("PEAR" "APEX")(2:3) TO X.
           IF NOT (X = "PEX")
               DISPLAY "BAD MINX2" MOVE 1 TO E.
           MOVE FUNCTION MIN("B" "A") TO X.
           IF E = 0 DISPLAY "S21MINX OK" ELSE DISPLAY "S21MINX FAIL".
           STOP RUN.
