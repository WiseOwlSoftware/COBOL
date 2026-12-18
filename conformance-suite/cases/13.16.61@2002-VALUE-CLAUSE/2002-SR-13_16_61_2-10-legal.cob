      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-10-legal
      *> rules: [2002-SR-13.16.61.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR10 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALREDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(4) VALUE "ABCD".
       01  WS-B REDEFINES WS-A.
           05  WS-B1 PIC X(2).
           05  WS-B2 PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY WS-B1
           DISPLAY WS-B2
           STOP RUN.
