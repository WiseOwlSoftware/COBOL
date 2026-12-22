      *>--- conformance-case
      *> id: 2014-GR-13_18_1_3-2
      *> rules: [2014-GR-13.18.1.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.1.3 GR2 (ALIGNED clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALGGR2.
      * 2014 13.18.1.3 GR2: each occurrence of an ALIGNED bit group
      * table starts a new byte.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 H PIC 1 USAGE BIT.
          05 T GROUP-USAGE BIT OCCURS 3 ALIGNED.
             10 T1 PIC 1(2).
       01 TB-IMG REDEFINES TB PIC 1(32) USAGE BIT.
       PROCEDURE DIVISION.
           MOVE ALL B"0" TO TB-IMG
           MOVE B"1" TO H
           MOVE B"11" TO T1 (1)
           MOVE B"10" TO T1 (2)
           MOVE B"01" TO T1 (3)
           IF FUNCTION BYTE-LENGTH (TB) = 4
               DISPLAY "FOUR BYTES"
           ELSE
               DISPLAY "NOT FOUR BYTES"
           END-IF
           DISPLAY "IMG=" TB-IMG
           STOP RUN.
