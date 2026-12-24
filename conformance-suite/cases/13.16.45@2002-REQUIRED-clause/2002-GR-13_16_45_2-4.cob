      *>--- conformance-case
      *> id: 2002-GR-13_16_45_2-4
      *> rules: [2002-GR-13.16.45.2-4]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.45.2 GR4 (REQUIRED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Without a terminal operator, what observable outcome
      *> does the 2002 text define when ACCEPT SCR runs on a REQUIRED
      *> USING field already holding 'ALPHA', so a batch program could
      *> show it? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REQTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ALPHA".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-NAME REQUIRED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-NAME NOT = SPACES
               DISPLAY "USING FIELD FILLED"
           ELSE
               DISPLAY "USING FIELD EMPTY"
           END-IF
           DISPLAY WS-NAME
           STOP RUN.
