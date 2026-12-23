      *>--- conformance-case
      *> id: GR-8_4_3_4_4-1
      *> rules: [GR-8.4.3.4.4-1, GR-9.3.6-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.4.4 GR1 (Inline method invocation). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Calc.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TWICE AS "Twice".
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END METHOD TWICE.
       END FACTORY.
       END CLASS Calc.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Calc.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9(4) VALUE 21.
       01 W-R PIC 9(4).
       PROCEDURE DIVISION.
           DISPLAY Calc :: "Twice" (W-N)
           MOVE Calc :: "Twice" (W-N) TO W-R
           DISPLAY W-R
           COMPUTE W-R = Calc :: "Twice" (W-N) + 1
           DISPLAY W-R
           STOP RUN.
       END PROGRAM MAINPROG.
