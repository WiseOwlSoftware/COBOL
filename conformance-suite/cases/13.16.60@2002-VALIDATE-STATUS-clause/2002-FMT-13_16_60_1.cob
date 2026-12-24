      *>--- conformance-case
      *> id: 2002-FMT-13_16_60_1
      *> rules: [2002-FMT-13.16.60.1, 2014-FMT-13.18.62.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.1 (VALIDATE-STATUS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  F1  PIC 9(3).
           05  F2  PIC 9(3).
       01  STATS.
           05  S1  PIC X VALIDATE-STATUS IS "E" WHEN ERROR
                         ON FORMAT FOR F1.
           05  S2  PIC X VALIDATE-STATUS IS "N" WHEN NO ERROR
                         ON FORMAT FOR F2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO STATS
           MOVE "ABC123" TO REC
           VALIDATE REC
           DISPLAY "S1=" S1
           DISPLAY "S2=" S2
           STOP RUN.
