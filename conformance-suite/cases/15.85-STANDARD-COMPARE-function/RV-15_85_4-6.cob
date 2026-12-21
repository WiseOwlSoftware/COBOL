      *>--- conformance-case
      *> id: RV-15_85_4-6
      *> rules: [RV-15.85.4-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.85.4 RV6 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-B PIC X(3) VALUE "ABD".
       01 WS-R PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION STANDARD-COMPARE(WS-A WS-A) TO WS-R
           DISPLAY "EQ:" WS-R
           MOVE FUNCTION STANDARD-COMPARE(WS-A WS-B) TO WS-R
           DISPLAY "LT:" WS-R
           MOVE FUNCTION STANDARD-COMPARE(WS-B WS-A) TO WS-R
           DISPLAY "GT:" WS-R
           STOP RUN.
