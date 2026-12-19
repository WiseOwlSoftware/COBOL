      *>--- conformance-case
      *> id: 2002-GR-14_5_10-2
      *> rules: [2002-GR-14.5.10-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.10 GR2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: If the
      *> run unit has been accessing messages with the message control
      *> system (MCS), remaining portions of any partially-received
      *> messages are eliminated from the queue; what the text leaves to
      *> the implementor, which this test does not show: The rule acts
      *> only on a run unit that uses MCS messages (CD, RECEIVE, SEND),
      *> and that communication facility is the optional Annex A
      *> element. The purge happens after the run unit ends, so no
      *> portable DISPLAY can show it. The test also DISPLAYs unedited
      *> numeric WS-COUNT (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.1-135); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RUNEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01 WS-EDIT PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START"
           PERFORM FINISH-PARA
           DISPLAY "AFTER PERFORM"
           GOBACK.
       FINISH-PARA.
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-EDIT
           DISPLAY "COUNT " WS-EDIT
           STOP RUN.
