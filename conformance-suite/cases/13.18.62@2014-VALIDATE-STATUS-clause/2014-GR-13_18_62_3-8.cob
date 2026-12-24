      *>--- conformance-case
      *> id: 2014-GR-13_18_62_3-8
      *> rules: [2014-GR-13.18.62.3-8]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.62.3 GR8 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSNESTOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 R OCCURS 2.
             10 D PIC 9 OCCURS 3.
       01 ST.
          05 SR OCCURS 2.
             10 S PIC X OCCURS 3
                    VALIDATE-STATUS "E" WHEN ERROR FOR D
                    VALIDATE-STATUS "K" WHEN NO ERROR FOR D.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1X3X56" TO REC
           MOVE ALL "-" TO ST
           VALIDATE REC
           DISPLAY ST
           STOP RUN.
