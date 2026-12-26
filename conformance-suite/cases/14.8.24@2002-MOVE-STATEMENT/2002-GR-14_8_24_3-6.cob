      *>--- conformance-case
      *> id: 2002-GR-14_8_24_3-6
      *> rules: [2002-GR-14.8.24.3-6, 2014-GR-14.9.24.3-11,
      *>    2002-GR-14.6.5-p3, GR-14.7.6-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.3 GR6 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:14.7.6: "Any item identification associated with a
      *> corresponding pair of operands is done at the start of the
      *> execution of the statement containing the CORRESPONDING
      *> phrase". S is 1 at the start, and the first pair stores 3
      *> into it. Both pairs go to T (1): 3Z2B3C. A compiler that
      *> reads S again for the second pair displays 3A2B3Z.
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
