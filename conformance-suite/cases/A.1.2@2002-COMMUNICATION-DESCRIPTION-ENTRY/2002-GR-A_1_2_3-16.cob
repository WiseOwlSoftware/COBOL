      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-16
      *> rules: [2002-GR-A.1.2.3-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR16 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDOUT16.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-DC
           TEXT LENGTH IS OUT-TL
           STATUS KEY IS OUT-SK
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OUT-EK
           SYMBOLIC DESTINATION IS OUT-SD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -7 TO OUT-DC
           DISPLAY OUT-DC
           MOVE 12345 TO OUT-TL
           DISPLAY OUT-TL
           MOVE "ABC" TO OUT-SK
           DISPLAY OUT-SK
           MOVE "XY" TO OUT-EK (1)
           MOVE "Z" TO OUT-EK (2)
           DISPLAY OUT-EK (1) OUT-EK (2)
           MOVE "ABCDEFGHIJKLMNOP" TO OUT-SD (1)
           MOVE "DEST2" TO OUT-SD (2)
           DISPLAY "[" OUT-SD (1) "]"
           DISPLAY "[" OUT-SD (2) "]"
           STOP RUN.
