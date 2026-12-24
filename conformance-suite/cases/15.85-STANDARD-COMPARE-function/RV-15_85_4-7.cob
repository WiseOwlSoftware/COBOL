      *>--- conformance-case
      *> id: RV-15_85_4-7
      *> rules: [RV-15.85.4-7, 2014-RV-15.79.3-7]
      *> accept: {from: 2014}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.4 RV7 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9.
       01 WS-A   PIC X(3) VALUE "ABC".
       01 WS-B   PIC X(3) VALUE "ABC".
       01  WS-LEN-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(FUNCTION STANDARD-COMPARE(WS-A WS-B))
             TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY "[" FUNCTION STANDARD-COMPARE(WS-A WS-B) "]"
           STOP RUN.
