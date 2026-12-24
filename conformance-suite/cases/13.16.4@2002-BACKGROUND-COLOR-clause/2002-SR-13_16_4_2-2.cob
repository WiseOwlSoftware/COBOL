      *>--- conformance-case
      *> id: 2002-SR-13_16_4_2-2
      *> rules: [2002-SR-13.16.4.2-2]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.4.2 SR2 (BACKGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 where the
      *> implementor supports the screen facility, the optional module
      *> A.4.2, and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BGCOLOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01 SCR-1 BACKGROUND-COLOR 7.
          05 LINE 1 COLUMN 1 VALUE "NAME:" BACKGROUND-COLOR 0.
          05 LINE 1 COLUMN 7 PIC X(5) FROM WS-NAME
             BACKGROUND-COLOR 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BACKGROUND-COLOR 0 4 7 ACCEPTED"
           DISPLAY WS-NAME
           STOP RUN.
