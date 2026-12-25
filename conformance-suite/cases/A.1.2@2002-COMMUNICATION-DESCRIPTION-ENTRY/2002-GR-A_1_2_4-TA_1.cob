      *>--- conformance-case
      *> id: 2002-GR-A_1_2_4-TA_1
      *> rules: [2002-GR-A.1.2.4-TA.1, 2002-GR-A.2.6.3-4]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.4 Table A.1 (Communication description entry). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD OUTCD FOR OUTPUT
           DESTINATION COUNT IS DCNT
           TEXT LENGTH IS TLEN
           STATUS KEY IS SKEY
           ERROR KEY IS EKEY
           SYMBOLIC DESTINATION IS SDEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO DCNT
           MOVE 5 TO TLEN
           MOVE "OUTQ" TO SDEST
           SEND OUTCD FROM MSG
           DISPLAY SKEY
           STOP RUN.
