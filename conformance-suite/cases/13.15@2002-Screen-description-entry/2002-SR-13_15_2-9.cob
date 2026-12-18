      *>--- conformance-case
      *> id: 2002-SR-13_15_2-9
      *> rules: [2002-SR-13.15.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.15.2 SR9 (Screen description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRSIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9(3) SIGN IS LEADING SEPARATE VALUE -123.
       01 WS-P PIC S9(3) SIGN IS TRAILING SEPARATE VALUE 45.
       SCREEN SECTION.
       01 S-SCR.
          05 S-NUM LINE 1 COLUMN 1 PIC S9(3)
             SIGN IS LEADING SEPARATE FROM WS-N.
          05 S-POS LINE 2 COLUMN 1 PIC S9(3)
             SIGN IS TRAILING SEPARATE FROM WS-P.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-N
           DISPLAY WS-P
           STOP RUN.
