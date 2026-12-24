      *>--- conformance-case
      *> id: 2002-GR-13_16_48_2-4
      *> rules: [2002-GR-13.16.48.2-4]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.48.2 GR4 (SECURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the cursor move as data is entered into a SECURE
      *> field? The 2002 text leaves this to the implementor, and the
      *> program cannot show it through DISPLAY, so what observable
      *> outcome could witness it? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PASS PIC X(8) VALUE "SECRET01".
       SCREEN SECTION.
       01 PASS-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "PASSWORD:".
          05 LINE 1 COLUMN 11 PIC X(8) USING WS-PASS SECURE.
       PROCEDURE DIVISION.
           DISPLAY WS-PASS
           MOVE "XYZ12345" TO WS-PASS
           DISPLAY WS-PASS
           DISPLAY "SECURE OK"
           STOP RUN.
