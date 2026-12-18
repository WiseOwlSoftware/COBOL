      *>--- conformance-case
      *> id: 2002-GR-15_1-5
      *> rules: [2002-GR-15.1-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.1 GR5 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC -9(3).
       01  E2 PIC -9(3).99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE E1 = FUNCTION INTEGER(-3.7)
           DISPLAY E1
           COMPUTE E1 = FUNCTION INTEGER-PART(-3.7)
           DISPLAY E1
           COMPUTE E2 = FUNCTION INTEGER(7.5)
           DISPLAY E2
           COMPUTE E2 = FUNCTION INTEGER-PART(-7.5)
           DISPLAY E2
           IF FUNCTION INTEGER(-0.5) < 0
               DISPLAY "SIGNED"
           ELSE
               DISPLAY "UNSIGNED"
           END-IF
           STOP RUN.
