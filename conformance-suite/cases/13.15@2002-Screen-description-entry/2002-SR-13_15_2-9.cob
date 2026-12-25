      *>--- conformance-case
      *> id: 2002-SR-13_15_2-9
      *> rules: [2002-SR-13.15.2-9, 2014-SR-13.17.2-9, SR-13.17.3-9]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.15.2 SR9 (Screen description entry). An output test:
      *> the program must translate and run at 2002 where the
      *> implementor supports the screen facility, the optional module
      *> A.4.2, and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: SR9 forbids SIGN only with
      *> the PICTURE LOCALE phrase, so these SIGN clauses are valid, but
      *> the program DISPLAYs the unedited numeric items WS-N and WS-P,
      *> which breaks portability; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRSIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9(3) SIGN IS LEADING SEPARATE VALUE -123.
       01 WS-P PIC S9(3) SIGN IS TRAILING SEPARATE VALUE 45.
       01 WS-E PIC +999.
       SCREEN SECTION.
       01 S-SCR.
          05 S-NUM LINE 1 COLUMN 1 PIC S9(3)
             SIGN IS LEADING SEPARATE FROM WS-N.
          05 S-POS LINE 2 COLUMN 1 PIC S9(3)
             SIGN IS TRAILING SEPARATE FROM WS-P.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           MOVE WS-P TO WS-E
           DISPLAY WS-E
           STOP RUN.
