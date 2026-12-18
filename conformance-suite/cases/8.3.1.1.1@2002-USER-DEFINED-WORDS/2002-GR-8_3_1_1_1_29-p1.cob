      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_29-p1
      *> rules: [2002-GR-8.3.1.1.1.29-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.29 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPENM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T PIC 9(3) TYPEDEF.
       01 NAME-T TYPEDEF.
          05 FIRST-PART PIC X(3).
          05 SECOND-PART PIC 9(2).
       01 WS-N TYPE AMT-T.
       01 WS-A TYPE NAME-T.
       PROCEDURE DIVISION.
           MOVE 7 TO WS-N
           DISPLAY WS-N
           MOVE "ABC" TO FIRST-PART OF WS-A
           MOVE 42 TO SECOND-PART OF WS-A
           DISPLAY WS-A
           STOP RUN.
