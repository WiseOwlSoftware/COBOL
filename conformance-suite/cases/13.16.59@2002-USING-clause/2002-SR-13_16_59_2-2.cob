      *>--- conformance-case
      *> id: 2002-SR-13_16_59_2-2
      *> rules: [2002-SR-13.16.59.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.59.2 SR2 (USING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USINGT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4) VALUE 1234.
       01 WS-ED  PIC Z,ZZ9.
       SCREEN SECTION.
       01 SCR.
          05 SCR-F LINE 1 COLUMN 1 PIC Z,ZZ9 USING WS-NUM.
       PROCEDURE DIVISION.
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
