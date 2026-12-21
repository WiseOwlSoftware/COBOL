      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-30
      *> rules: [2002-GR-A.1.2.3-30]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR30 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR30: if data-name-3 is changed when
      *> scheduled by the MCS, any statement referencing cd-name-1 is
      *> unsuccessful; scheduling and the MCS lie outside the program;
      *> what the text leaves to the implementor, which this test does
      *> not show: The communication facility of Annex A is optional,
      *> and GR30 acts only when 'the program is scheduled by the MCS',
      *> which no program can arrange. The test also DISPLAYs unedited
      *> numeric WS-LEN, whose device form is the implementor's; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINIT30.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN  PIC Z9.
       COMMUNICATION SECTION.
       CD IO-CD FOR INITIAL I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-TLEN
           END KEY IS IO-EKEY
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH(IO-TERM) TO WS-LEN
           DISPLAY "TERM LENGTH " WS-LEN
           DISPLAY "DATA-NAME-3 NOT CHANGED"
           STOP RUN.
