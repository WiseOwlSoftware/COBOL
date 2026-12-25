      *>--- conformance-case
      *> id: 2002-FMT-8_8_4_1_2_1
      *> rules: [2002-FMT-8.8.4.1.2.1, 2014-GR-8.8.4.1.2.3-2,
      *>    2014-FMT-8.8.4.1.2.1, 2002-GR-8.8.4.1.2.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.2.1 (Boolean condition). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"1".
       01 B0 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
           IF B1 B-AND B0
               DISPLAY "T1"
           ELSE
               DISPLAY "F1"
           END-IF
           IF NOT B0
               DISPLAY "T2"
           ELSE
               DISPLAY "F2"
           END-IF
           IF B1 B-OR B0
               DISPLAY "T3"
           ELSE
               DISPLAY "F3"
           END-IF
           STOP RUN.
