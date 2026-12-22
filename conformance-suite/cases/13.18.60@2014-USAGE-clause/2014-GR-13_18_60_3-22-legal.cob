      *>--- conformance-case
      *> id: 2014-GR-13_18_60_3-22-legal
      *> rules: [2014-GR-13.18.60.3-22]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.3 GR22 (USAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRADDR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 F1 PIC X(4).
       01 PT TYPEDEF USAGE POINTER TO TT.
       01 P TYPE PT.
       01 C TYPE TT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF C
           IF P NOT = NULL
               DISPLAY "SET"
           END-IF
           STOP RUN.
