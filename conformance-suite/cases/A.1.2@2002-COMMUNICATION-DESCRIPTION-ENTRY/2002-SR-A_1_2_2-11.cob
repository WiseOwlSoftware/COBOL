      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-11
      *> rules: [2002-SR-A.1.2.2-11]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR11 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDNOOCC.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-DC
           TEXT LENGTH IS OUT-TL
           STATUS KEY IS OUT-SK
           ERROR KEY IS OUT-EK
           SYMBOLIC DESTINATION IS OUT-SD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1" TO OUT-EK
           MOVE "TERM01" TO OUT-SD
           DISPLAY "[" OUT-EK "]"
           DISPLAY "[" OUT-SD "]"
           STOP RUN.
