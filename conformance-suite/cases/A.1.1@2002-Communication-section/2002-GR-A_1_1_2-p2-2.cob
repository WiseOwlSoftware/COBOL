      *>--- conformance-case
      *> id: 2002-GR-A_1_1_2-p2-2
      *> rules: [2002-GR-A.1.1.2-p2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.1.2 p2 (Communication section). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDREC.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 CD-REC.
          05 PART-A.
             10 A1      PIC X(3).
             10 FILLER  PIC X.
          05 PART-B     PIC 9(2).
          05 TBL        OCCURS 3 TIMES PIC X(2).
          05 FILLER     PIC X(75).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO CD-REC
           MOVE "ABC" TO A1
           MOVE 42 TO PART-B
           MOVE "XY" TO TBL (2)
           DISPLAY PART-A
           DISPLAY A1
           DISPLAY PART-B
           DISPLAY TBL (2)
           DISPLAY CD-REC (1:6)
           STOP RUN.
