      *>--- conformance-case
      *> id: 2002-RV-15_17-p2-2
      *> rules: [2002-RV-15.17-p2, 2014-RV-15.6-T22.13,
      *>    2014-RV-15.19-p2, 2002-RV-15.5-T22.12]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.17 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOITYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(8).
       01 WS-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-N = FUNCTION MOD
               (FUNCTION DATE-OF-INTEGER (1) 10000)
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           COMPUTE WS-N = FUNCTION MOD
               (FUNCTION DATE-OF-INTEGER (146097) 1000000)
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           STOP RUN.
