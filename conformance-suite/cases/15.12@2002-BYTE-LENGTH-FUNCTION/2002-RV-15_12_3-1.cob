      *>--- conformance-case
      *> id: 2002-RV-15_12_3-1
      *> rules: [2002-RV-15.12.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.12.3 RV1 (BYTE-LENGTH function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABCDE".
       01 WS-N PIC 9(4).
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION BYTE-LENGTH(WS-A) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
