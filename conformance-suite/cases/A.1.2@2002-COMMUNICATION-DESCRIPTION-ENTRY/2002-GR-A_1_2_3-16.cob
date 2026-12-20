      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-16
      *> rules: [2002-GR-A.1.2.3-16]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR16 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR16: DESTINATION COUNT is integer without
      *> sign in positions 1-4; TEXT LENGTH 4 digits; STATUS KEY 2
      *> chars; ERROR KEY 1 char; SYMBOLIC DESTINATION 12 chars; what
      *> the text leaves to the implementor, which this test does not
      *> show: The communication section is the communication facility
      *> of Annex A, which an implementation may omit. Even acceptance
      *> of a CD is not portable. The test also DISPLAYs unedited
      *> numeric OUT-DC and OUT-TL, whose display form the implementor
      *> chooses; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDOUT16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED-NUM PIC -(4)9.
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
           MOVE OUT-DC TO ED-NUM
           DISPLAY ED-NUM
           MOVE 12345 TO OUT-TL
           MOVE OUT-TL TO ED-NUM
           DISPLAY ED-NUM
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
