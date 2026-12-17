      *>--- conformance-case
      *> id: 2002-FMT-13_16_42_1
      *> rules: [2002-FMT-13.16.42.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.1 (REDEFINES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-A PIC X(4) VALUE "ABCD".
          05 REDEFINES WS-A.
             10 WS-C1 PIC X(2).
             10 WS-C2 PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY WS-C1
           DISPLAY WS-C2
           STOP RUN.
