      *>--- conformance-case
      *> id: 2002-GR-13_14_3-1
      *> rules: [2002-GR-13.14.3-1, 2014-GR-13.16.3-1,
      *>    2014-GR-8.5.2.4-3, 2002-GR-8.5.2.4-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.14.3 GR1 (Data description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUBIT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BG GROUP-USAGE BIT.
           05  INNER.
               10  F1 PIC 1 USAGE BIT.
               10  F2 PIC 1 USAGE BIT.
           05  F3 PIC 1(2) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"00" TO F3
           MOVE B"10" TO INNER
           IF F1 = B"1"
               DISPLAY "F1 ON"
           ELSE
               DISPLAY "F1 OFF"
           END-IF
           IF F2 = B"0"
               DISPLAY "F2 OFF"
           ELSE
               DISPLAY "F2 ON"
           END-IF
           STOP RUN.
