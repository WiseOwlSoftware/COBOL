      *>--- conformance-case
      *> id: 2002-GR-14_6_5-4
      *> rules: [2002-GR-14.6.5-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.5 GR4 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GA.
          05 F1 PIC X(3).
          05 F2 PIC X OCCURS 2.
       01 GB.
          05 F1 PIC X(3).
          05 F2 PIC X OCCURS 2.
       PROCEDURE DIVISION.
           MOVE "AAABB" TO GA
           MOVE "CCCDD" TO GB
           MOVE CORRESPONDING GA TO GB
           DISPLAY GB
           STOP RUN.
