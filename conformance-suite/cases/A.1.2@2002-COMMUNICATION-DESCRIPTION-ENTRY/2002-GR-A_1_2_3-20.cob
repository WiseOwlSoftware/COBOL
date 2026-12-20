      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-20
      *> rules: [2002-GR-A.1.2.3-20]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR20 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Each occurrence of the data item referenced
      *> by data-name-5 contains a symbolic destination name previously
      *> known to the MCS. These symbolic destination names shall follow
      *> the rules for system-names; what the text leaves to the
      *> implementor, which this test does not show: The communication
      *> facility of Annex A is optional, so an implementation may omit
      *> the CD entry. Which destination names are 'previously known to
      *> the MCS' is set by the MCS, not the 2002 text. The original
      *> also DISPLAYs unedited numeric DEST-CNT; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDOUT5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED-CNT PIC Z(3)9.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           TEXT LENGTH IS TXT-LEN
           STATUS KEY IS STAT-KEY
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO DEST-CNT
           MOVE "TERMA" TO SYM-DEST (1)
           MOVE "TERMB" TO SYM-DEST (2)
           DISPLAY "[" SYM-DEST (1) "]"
           DISPLAY "[" SYM-DEST (2) "]"
           MOVE DEST-CNT TO ED-CNT
           DISPLAY ED-CNT
           STOP RUN.
