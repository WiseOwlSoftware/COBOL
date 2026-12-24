      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_2_1-L2_1-2
      *> rules: [2002-GR-14.5.2.1.2.1-L2.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.2.1.2.1 GRL2.1 (Initial and last-used states of
      *> data). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by
      *> inventory-2002 w4 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC XX VALUE "WS".
       LOCAL-STORAGE SECTION.
       01 LS-A PIC XX VALUE "LS".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 CD-REC.
          05 CD-NAME PIC X(12).
          05 CD-REST PIC X(75).
       CD CD-OUT FOR OUTPUT.
       01 CDO-REC.
          05 CDO-X PIC XX VALUE "CD".
          05 CDO-N PIC 99 VALUE 42.
          05 CDO-REST PIC X(19).
       PROCEDURE DIVISION.
           DISPLAY WS-A " " LS-A " " CDO-X " " CDO-N
           STOP RUN.
