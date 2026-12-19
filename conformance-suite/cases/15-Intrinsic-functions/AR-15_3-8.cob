      *>--- conformance-case
      *> id: AR-15_3-8
      *> rules: [AR-15.3-8]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.3 AR8 (Intrinsic functions). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOC IS "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-COMPARE("ABC" "ABC" MY-LOC) TO RES
           DISPLAY RES
           IF FUNCTION LOCALE-COMPARE("XYZ" "XYZ" MY-LOC) = "="
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
