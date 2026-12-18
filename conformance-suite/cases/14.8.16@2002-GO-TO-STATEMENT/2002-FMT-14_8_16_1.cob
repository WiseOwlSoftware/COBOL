      *>--- conformance-case
      *> id: 2002-FMT-14_8_16_1
      *> rules: [2002-FMT-14.8.16.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.16.1 (GO TO statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           GO TO P1 P2 P3 DEPENDING ON WS-N.
       P1.
           DISPLAY "P1".
           GO TO FIN.
       P2.
           DISPLAY "P2".
           GO TO FIN.
       P3.
           DISPLAY "P3".
       FIN.
           DISPLAY "END".
           STOP RUN.
