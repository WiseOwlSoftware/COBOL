      *>--- conformance-case
      *> id: 2002-GR-14_8_24_3-6
      *> rules: [2002-GR-14.8.24.3-6, 2014-GR-14.9.24.3-11,
      *>    2002-GR-14.6.5-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.3 GR6 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 T OCCURS 3 TIMES.
             10 K PIC 9.
             10 V PIC X.
       01 REC-R REDEFINES REC.
          05 S PIC 9.
          05 FILLER PIC X(5).
       01 SRC.
          05 K PIC 9 VALUE 3.
          05 V PIC X VALUE "Z".
       PROCEDURE DIVISION.
           MOVE "1A2B3C" TO REC
           MOVE CORRESPONDING SRC TO T (S)
           DISPLAY REC
           STOP RUN.
