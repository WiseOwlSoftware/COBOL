      *>--- conformance-case
      *> id: 2014-GR-14_9_24_3-11
      *> rules: [2014-GR-14.9.24.3-11]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.24.3 GR11 (MOVE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R056G11.
      *> 2014:14.9.24.3 GR11 NOTE: bit groups and national groups are
      *> processed as groups by MOVE CORRESPONDING, so their
      *> subordinate items pair by name, not by position. An
      *> elementary move of the whole group would give ABCD and
      *> 10100101.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 BG GROUP-USAGE BIT.
             10 B1 PIC 1(4) USAGE BIT VALUE B"1010".
             10 B2 PIC 1(4) USAGE BIT VALUE B"0101".
          05 NG GROUP-USAGE NATIONAL.
             10 N1 PIC N(2) VALUE N"AB".
             10 N2 PIC N(2) VALUE N"CD".
       01 G2.
          05 NG GROUP-USAGE NATIONAL.
             10 N2 PIC N(2) VALUE N"??".
             10 N1 PIC N(2) VALUE N"??".
          05 BG GROUP-USAGE BIT.
             10 B2 PIC 1(4) USAGE BIT VALUE B"0000".
             10 B1 PIC 1(4) USAGE BIT VALUE B"0000".
       01 G3 GROUP-USAGE BIT.
          05 B2 PIC 1(4) USAGE BIT VALUE B"0000".
          05 B1 PIC 1(4) USAGE BIT VALUE B"0000".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY "NG=[" NG OF G2 "]".
           DISPLAY "BG=[" BG OF G2 "]".
           MOVE CORRESPONDING BG OF G1 TO G3.
           DISPLAY "G3=[" G3 "]".
           STOP RUN.
