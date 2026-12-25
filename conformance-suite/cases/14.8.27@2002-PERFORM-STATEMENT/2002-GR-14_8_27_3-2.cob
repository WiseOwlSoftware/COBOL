      *>--- conformance-case
      *> id: 2002-GR-14_8_27_3-2
      *> rules: [2002-GR-14.8.27.3-2, 2014-GR-14.9.27.3-2,
      *>    2014-GR-14.9.27.3-6, 2002-GR-14.8.27.3-6,
      *>    2002-FMT-14.8.27.1, 2014-FMT-14.9.27.1, FMT-14.9.28.2,
      *>    GR-14.9.28.4-8, GR-14.9.28.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.27.3 GR2 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 THRU P3
           DISPLAY "BACK"
           PERFORM P2
           PERFORM
               ADD 1 TO WS-N
               MOVE WS-N TO WS-N-E
               DISPLAY "INLINE " WS-N-E
           END-PERFORM
           STOP RUN.
       P1.
           DISPLAY "P1".
       P2.
           DISPLAY "P2".
       P3.
           DISPLAY "P3".
