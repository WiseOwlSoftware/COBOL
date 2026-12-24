      *>--- conformance-case
      *> id: 2014-GR-8_5_1_6_3_5_3-p1
      *> rules: [2014-GR-8.5.1.6.3.5.3-p1]
      *> accept: [2014]
      *> requires: [2014-A.4.3]
      *> source-format: fixed
      *>---
      *> §2014:8.5.1.6.3.5.3 p1 (Operations on entire tables). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S.
          05 S-A PIC X(2) VALUE "PQ".
       01 V.
          05 VA PIC X(2).
          05 VT PIC X(3) OCCURS DYNAMIC CAPACITY IN VC FROM 2.
       01 V0.
          05 WA PIC X(2).
          05 WT PIC X(3) OCCURS DYNAMIC CAPACITY IN WC.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "111" TO VT(1) MOVE "555" TO VT(5)
           MOVE "333" TO WT(3)
           MOVE S TO V
           MOVE S TO V0
           MOVE VC TO N
           MOVE N TO N-E
           DISPLAY N-E "[" VA "][" VT(1) "][" VT(5) "]"
           MOVE WC TO N
           MOVE N TO N-E
           DISPLAY N-E "[" WA "][" WT(1) "][" WT(3) "]"
           STOP RUN.
