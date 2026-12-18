      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-16
      *> rules: [2002-SR-13.16.58.2-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR16 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-N PIC 9(3) VALUE 42.
       SCREEN SECTION.
       01 SCR-1.
          05 LINE 1 COLUMN 1 PIC X(5) USAGE DISPLAY FROM WS-A.
          05 LINE 2 COLUMN 1 PIC 9(3) USAGE IS DISPLAY FROM WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A
           DISPLAY WS-N
           STOP RUN.
