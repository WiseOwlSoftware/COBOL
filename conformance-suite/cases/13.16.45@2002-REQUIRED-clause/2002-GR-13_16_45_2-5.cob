      *>--- conformance-case
      *> id: 2002-GR-13_16_45_2-5
      *> rules: [2002-GR-13.16.45.2-5]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.45.2 GR5 (REQUIRED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text give any non-interactive,
      *> deterministic way to end an ACCEPT screen with a function key,
      *> so a program could show REQUIRED is then not effective? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REQKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ABCDE".
       01 WS-FLAG PIC X VALUE "N".
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-NAME REQUIRED.
       PROCEDURE DIVISION.
           IF WS-FLAG = "Y"
               ACCEPT SCR
           END-IF
           DISPLAY RESULT-GAP
           DISPLAY WS-NAME
           DISPLAY RESULT-GAP
           DISPLAY "DONE"
           STOP RUN.
