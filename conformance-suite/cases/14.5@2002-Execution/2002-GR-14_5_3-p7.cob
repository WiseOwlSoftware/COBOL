      *>--- conformance-case
      *> id: 2002-GR-14_5_3-p7
      *> rules: [2002-GR-14.5.3-p7, 2014-GR-14.6.3-p7, GR-14.6.2.2-p4,
      *>    2014-GR-14.6.2.1.1-p4, 2002-GR-14.5.2.1.1-p4, GR-14.6.3-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.5.3 p7 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NONEXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE".
           STOP RUN.
       NEXT-PARA.
           DISPLAY "AFTER".
           STOP RUN.
