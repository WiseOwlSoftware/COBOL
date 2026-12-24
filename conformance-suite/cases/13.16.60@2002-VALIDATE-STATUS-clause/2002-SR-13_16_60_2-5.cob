      *>--- conformance-case
      *> id: 2002-SR-13_16_60_2-5
      *> rules: [2002-SR-13.16.60.2-5, 2014-SR-13.18.62.2-6]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.2 SR5 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 F1 PIC 9(3).
          05 G2.
             10 F2 PIC 9(3).
       01 STATS.
          05 S1 PIC X VALUE "-"
             VALIDATE-STATUS IS "E" WHEN ERROR FOR F1
             VALIDATE-STATUS IS "N" WHEN NO ERROR FOR F1.
          05 S2 PIC X VALUE "-"
             VALIDATE-STATUS IS "E" WHEN ERROR FOR F2
             VALIDATE-STATUS IS "N" WHEN NO ERROR FOR F2.
       PROCEDURE DIVISION.
           MOVE 123 TO F1
           MOVE "ABC" TO G2
           VALIDATE REC
           DISPLAY "S1=" S1
           DISPLAY "S2=" S2
           STOP RUN.
