      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-19
      *> rules: [2002-GR-14.8.1.3-19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR19 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does GR19 ('each screen item is displayed on the
      *> terminal screen in accordance with any attributes') fix any
      *> outcome a program can observe, or is the terminal rendering
      *> outside conformance testing? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR19.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ABCDE".
       01 WS-RUN  PIC X VALUE "N".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(5) USING WS-NAME HIGHLIGHT.
       PROCEDURE DIVISION.
           IF WS-RUN = "Y"
              DISPLAY SCR
              ACCEPT SCR
           END-IF
           DISPLAY WS-NAME
           DISPLAY "DONE"
           STOP RUN.
