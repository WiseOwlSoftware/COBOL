      *>--- conformance-case
      *> id: SR-13_18_60_3-5
      *> rules: [SR-13.18.60.3-5, 2014-SR-13.18.60.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR5 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-BITS      PIC 1(4) USAGE BIT VALUE B"1010".
       01  WS-BITS2     PIC 1(4) USAGE BIT.
       01  WS-DISP      PIC 1(4) USAGE DISPLAY.
       01  WS-DISP-E PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-BITS TO WS-DISP
           MOVE WS-DISP TO WS-DISP-E
           DISPLAY WS-DISP-E
           IF WS-BITS = B"1010"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE B"11" TO WS-BITS2
           MOVE WS-BITS2 TO WS-DISP
           MOVE WS-DISP TO WS-DISP-E
           DISPLAY WS-DISP-E
           STOP RUN.
