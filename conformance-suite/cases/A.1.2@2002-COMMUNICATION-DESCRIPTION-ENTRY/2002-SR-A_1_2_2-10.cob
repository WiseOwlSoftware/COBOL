      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-10
      *> rules: [2002-SR-A.1.2.2-10]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR10 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: SR10: Data-name-1 ... data-name-5 shall be
      *> unique within a CD entry. GR16: data-name-1 is PIC 9(4),
      *> data-name-2 PIC 9(4), data-name-5 PIC X(12); what the text
      *> leaves to the implementor, which this test does not show: The
      *> CD entry belongs to the communication facility of Annex A, an
      *> optional element the 2002 text lets an implementation omit.
      *> Whether any CD entry is accepted at all is left open.
      *> Separately, DISPLAY of unedited numeric DEST-CNT and TXT-LEN
      *> has an implementor-defined device form; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDUNIQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED-CNT PIC Z(3)9.
       01 ED-LEN PIC Z(3)9.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           TEXT LENGTH IS TXT-LEN
           STATUS KEY IS STAT-KEY
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO DEST-CNT
           MOVE 25 TO TXT-LEN
           MOVE "00" TO STAT-KEY
           MOVE "0" TO ERR-KEY
           MOVE "TERM1" TO SYM-DEST
           MOVE DEST-CNT TO ED-CNT
           MOVE TXT-LEN TO ED-LEN
           DISPLAY "[" ED-CNT "]"
           DISPLAY "[" ED-LEN "]"
           DISPLAY STAT-KEY
           DISPLAY ERR-KEY
           DISPLAY "[" SYM-DEST "]"
           STOP RUN.
