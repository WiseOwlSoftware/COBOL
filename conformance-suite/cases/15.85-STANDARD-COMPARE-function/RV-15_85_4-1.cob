      *>--- conformance-case
      *> id: RV-15_85_4-1
      *> rules: [RV-15.85.4-1, GR-A.3-25, 2014-RV-15.6-T22.73,
      *>    RV-15.85.1-p2, 2014-RV-15.79.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.4 RV1 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * Default ordering level for FUNCTION STANDARD-COMPARE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC X.
       PROCEDURE DIVISION.
      * Argument-4 omitted: the highest level is used.
      * Case differs, so the result is not "=".
           MOVE FUNCTION STANDARD-COMPARE("a", "A") TO WS-R
           IF WS-R = "="
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "DIFFERENT"
           END-IF
      * Identical strings compare equal at every level.
           MOVE FUNCTION STANDARD-COMPARE("abc", "abc") TO WS-R
           DISPLAY WS-R
      * The base letters differ: c precedes d.
           MOVE FUNCTION STANDARD-COMPARE("abc", "abd") TO WS-R
           DISPLAY WS-R
           STOP RUN.
