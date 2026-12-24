      *>--- conformance-case
      *> id: AR-15_85_3-5
      *> rules: [AR-15.85.3-5, RV-15.6-T21.79, 2014-AR-15.79.2-5]
      *> accept: {from: 2014}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.3 AR5 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC X(3) VALUE "abc".
       01 WS-B    PIC X(3) VALUE "ABD".
       01 WS-L    PIC X VALUE "a".
       01 WS-U    PIC X VALUE "B".
       01 WS-R    PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION STANDARD-COMPARE (WS-L WS-U) TO WS-R
           DISPLAY WS-R
           MOVE FUNCTION STANDARD-COMPARE (WS-U WS-L) TO WS-R
           DISPLAY WS-R
           MOVE FUNCTION STANDARD-COMPARE (WS-A WS-B) TO WS-R
           DISPLAY WS-R
           MOVE FUNCTION STANDARD-COMPARE (WS-A WS-A) TO WS-R
           DISPLAY WS-R
           STOP RUN.
