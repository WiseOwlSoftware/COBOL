      *>--- conformance-case
      *> id: AR-15_85_3-2
      *> rules: [AR-15.85.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.3 AR2 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC X(3) VALUE "ABC".
       01  WS-B    PIC X(3) VALUE "ABC".
       01  WS-C    PIC X(3) VALUE "ABD".
       01  WS-R    PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION STANDARD-COMPARE (WS-A WS-B) TO WS-R
           DISPLAY WS-R
           MOVE FUNCTION STANDARD-COMPARE (WS-A WS-C) TO WS-R
           DISPLAY WS-R
           MOVE FUNCTION STANDARD-COMPARE (WS-C WS-A) TO WS-R
           DISPLAY WS-R
           STOP RUN.
