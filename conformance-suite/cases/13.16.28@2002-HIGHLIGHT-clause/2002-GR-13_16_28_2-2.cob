      *>--- conformance-case
      *> id: 2002-GR-13_16_28_2-2
      *> rules: [2002-GR-13.16.28.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.28.2 GR2 (HIGHLIGHT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text define any observable program
      *> result, beyond terminal rendering intensity, by which a
      *> HIGHLIGHT screen item differs from one without it? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HILITE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(5) VALUE "HELLO".
       01 WS-FLAG PIC 9 VALUE 0.
       SCREEN SECTION.
       01 SCR-MAIN.
           05 SCR-TEXT LINE 1 COLUMN 1 PIC X(5) FROM WS-MSG
              HIGHLIGHT.
       PROCEDURE DIVISION.
           IF WS-FLAG = 1
               DISPLAY SCR-MAIN
           END-IF
           DISPLAY WS-MSG
           DISPLAY "DONE"
           STOP RUN.
