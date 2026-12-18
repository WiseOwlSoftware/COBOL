      *>--- conformance-case
      *> id: 2002-RV-15_3_1-2
      *> rules: [2002-RV-15.3.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.3.1 RV2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Since this rule only marks equivalent-expression
      *> results as implementor-defined, which DISPLAYed value, if any,
      *> does it itself fix rather than leave to the implementor? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQVEXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-SUM   PIC 99.
       01 W-MOD   PIC 9.
       01 W-REM   PIC -9.
       01 W-MEAN  PIC 9.
       01 A       PIC S99 VALUE -11.
       01 B       PIC 9 VALUE 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-SUM = FUNCTION SUM(3 4 5)
           COMPUTE W-MOD = FUNCTION MOD(A B)
           COMPUTE W-REM = FUNCTION REM(A B)
           COMPUTE W-MEAN = FUNCTION MEAN(2 4 6)
           DISPLAY W-SUM
           DISPLAY W-MOD
           DISPLAY W-REM
           DISPLAY W-MEAN
           STOP RUN.
