      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-2
      *> rules: [2002-SR-13.16.36.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR2 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 CNT PIC 9 VALUE 3.
       01 GRP-B.
          05 CNT PIC 9 VALUE 2.
       01 TBL.
          05 ELT PIC X OCCURS 1 TO 5 TIMES
                 DEPENDING ON CNT OF GRP-A.
       PROCEDURE DIVISION.
           MOVE "A" TO ELT (1).
           MOVE "B" TO ELT (2).
           MOVE "C" TO ELT (3).
           DISPLAY TBL.
           STOP RUN.
