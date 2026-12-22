      *>--- conformance-case
      *> id: 2014-GR-13_18_60_3-8
      *> rules: [2014-GR-13.18.60.3-8]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.3 GR8 (USAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATALIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 B1 PIC 1(3) USAGE BIT.
          05 N  PIC N USAGE NATIONAL.
          05 B2 PIC 1(3) USAGE BIT.
       01 L-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION BYTE-LENGTH(G) TO L-E
           DISPLAY "LEN=" L-E
           STOP RUN.
