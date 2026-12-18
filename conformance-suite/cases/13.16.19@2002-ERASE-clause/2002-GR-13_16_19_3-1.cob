      *>--- conformance-case
      *> id: 2002-GR-13_16_19_3-1
      *> rules: [2002-GR-13.16.19.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.19.3 GR1 (ERASE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text tie the screen state left by
      *> DISPLAY screen with ERASE LINE/SCREEN to any program output, so
      *> that clearing could be observed? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ERASETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(10) VALUE "ERASE OK".
       01 WS-RUN PIC 9 VALUE 0.
       SCREEN SECTION.
       01 SCR-1.
          05 LINE 1 COLUMN 1 PIC X(10) FROM WS-MSG ERASE LINE.
          05 LINE 2 COLUMN 1 VALUE "DONE" ERASE SCREEN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-RUN = 1
              DISPLAY SCR-1
           END-IF
           DISPLAY WS-MSG
           DISPLAY "DONE"
           STOP RUN.
