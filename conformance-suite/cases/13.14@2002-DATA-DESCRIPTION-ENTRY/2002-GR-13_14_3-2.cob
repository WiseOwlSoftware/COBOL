      *>--- conformance-case
      *> id: 2002-GR-13_14_3-2
      *> rules: [2002-GR-13.14.3-2, 2014-GR-13.16.3-2,
      *>    2014-FMT-13.18.29.1, 2014-GR-8.5.2.8-3, 2002-GR-8.5.2.7-4,
      *>    2002-GR-14.8.24.3-2, 2002-FMT-13.16.27.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.14.3 GR2 (Data description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUNIMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 SUB.
             10 N1 PIC N(2).
             10 N2 PIC N(2).
          05 N3 PIC N(2) VALUE N"ZZ".
       PROCEDURE DIVISION.
           MOVE "AB" TO SUB
           IF N1 = N"AB" AND N2 = SPACES AND N3 = N"ZZ"
               DISPLAY "IMPLIED NATIONAL"
           ELSE
               DISPLAY "NOT NATIONAL"
           END-IF
           STOP RUN.
