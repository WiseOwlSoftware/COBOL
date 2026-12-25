      *>--- conformance-case
      *> id: 2002-GR-14_8_27_3-3
      *> rules: [2002-GR-14.8.27.3-3, 2014-GR-14.9.27.3-3,
      *>    2014-GR-14.9.27.3-6, 2002-GR-14.8.27.3-6, GR-14.9.28.4-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.27.3 GR3 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFTEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM PARA-A.
           DISPLAY "BACK1".
           PERFORM PARA-A THRU PARA-B.
           DISPLAY "BACK2".
           STOP RUN.
       PARA-A.
           DISPLAY "A".
       PARA-B.
           DISPLAY "B".
       PARA-C.
           DISPLAY "C".
