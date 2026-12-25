      *>--- conformance-case
      *> id: 2002-SR-13_15_2-1
      *> rules: [2002-SR-13.15.2-1, GR-13.18.20.4-1,
      *>    2014-GR-13.18.20.3-1, 2002-GR-13.16.18.3-1,
      *>    GR-13.18.33.1-p1, 2014-GR-13.18.33-p1,
      *>    2002-SR-13.16.18.2-2, 2014-SR-13.18.20.2-3, SR-13.18.20.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.15.2 SR1 (Screen description entry). An output test:
      *> the program must translate and run at 2002 where the
      *> implementor supports the screen facility, the optional module
      *> A.4.2, and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRNENT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(10) VALUE "ALPHA".
       SCREEN SECTION.
       01 MAIN-SCREEN.
          05 VALUE "NAME:" LINE 1 COLUMN 1.
          05 NAME-FIELD COLUMN 10 LINE 1 PIC X(10)
             USING WS-NAME.
          05 FILLER LINE 2 COLUMN 1 VALUE "END".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SCREEN DEFINED"
           DISPLAY WS-NAME
           STOP RUN.
