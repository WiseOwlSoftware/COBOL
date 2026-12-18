      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-4-legal
      *> rules: [2002-SR-13.16.42.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR4 (REDEFINES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-AREA PIC X(4) VALUE "WXYZ".
       01 B-AREA REDEFINES A-AREA.
          05 B1 PIC X(2).
          05 B2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY B1.
           DISPLAY B2.
           MOVE "PQ" TO B1.
           DISPLAY A-AREA.
           STOP RUN.
