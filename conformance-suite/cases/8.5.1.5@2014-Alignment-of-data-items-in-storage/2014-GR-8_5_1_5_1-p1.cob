      *>--- conformance-case
      *> id: 2014-GR-8_5_1_5_1-p1
      *> rules: [2014-GR-8.5.1.5.1-p1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.1.5.1 p1 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r43 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> G is an alphanumeric group: it starts at a byte boundary,
      *> though its first item is a bit item after the bit item B1.
       01 R.
          05 B1 PIC 1(3) USAGE BIT.
          05 G.
             10 G1 PIC 1(3) USAGE BIT.
      *> Control: a bit group in the same place packs.
       01 C.
          05 C1 PIC 1(3) USAGE BIT.
          05 CG GROUP-USAGE BIT.
             10 CG1 PIC 1(3).
       01 N PIC 9.
       01 N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION BYTE-LENGTH(R) TO N
           MOVE N TO N-E
           DISPLAY "GROUP=" N-E
           MOVE FUNCTION BYTE-LENGTH(C) TO N
           MOVE N TO N-E
           DISPLAY "BIT GROUP=" N-E
           MOVE X"00A0" TO R
           IF G1 = B"101" AND G = X"A0"
               DISPLAY "SECOND BYTE"
           ELSE
               DISPLAY "SHARED BYTE"
           END-IF
           STOP RUN.
