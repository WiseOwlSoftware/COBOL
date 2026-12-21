      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-2
      *> rules: [2002-GR-A.1.2.3-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR2 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR2: data-name-5 integer of 6 digits,
      *> data-name-6 of 8 digits, data-name-8 of 4 digits, data-name-11
      *> of 6 digits, all without an operational sign; the others X(12),
      *> X, XX; what the text leaves to the implementor, which this test
      *> does not show: The communication facility of Annex A is an
      *> optional element a 2002 implementation may omit, so a compiler
      *> may refuse any CD entry. The test also DISPLAYs unedited
      *> numeric items (CDATE, CTIME, CLEN, CCNT), whose device form
      *> 14.9.11.4 GR1 leaves to the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-DATE PIC X(6).
       01 W-TIME PIC X(8).
       01 W-LEN  PIC X(4).
       01 W-CNT  PIC X(6).
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CQ
           SYMBOLIC SUB-QUEUE-1 IS CSQ1
           SYMBOLIC SUB-QUEUE-2 IS CSQ2
           SYMBOLIC SUB-QUEUE-3 IS CSQ3
           MESSAGE DATE IS CDATE
           MESSAGE TIME IS CTIME
           SYMBOLIC SOURCE IS CSRC
           TEXT LENGTH IS CLEN
           END KEY IS CEND
           STATUS KEY IS CSTAT
           MESSAGE COUNT IS CCNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEFGHIJKLMNOP" TO CQ
           DISPLAY CQ
           MOVE "0123456789ABCDEF" TO CSQ1
           DISPLAY CSQ1
           MOVE 1234567 TO CDATE
           MOVE CDATE TO W-DATE
           DISPLAY W-DATE
           MOVE 123456789 TO CTIME
           MOVE CTIME TO W-TIME
           DISPLAY W-TIME
           MOVE "SOURCE-NAME-XYZ" TO CSRC
           DISPLAY CSRC
           MOVE 98765 TO CLEN
           MOVE CLEN TO W-LEN
           DISPLAY W-LEN
           MOVE -42 TO CLEN
           MOVE CLEN TO W-LEN
           DISPLAY W-LEN
           MOVE "XYZ" TO CEND
           DISPLAY CEND
           MOVE "987" TO CSTAT
           DISPLAY CSTAT
           MOVE 7654321 TO CCNT
           MOVE CCNT TO W-CNT
           DISPLAY W-CNT
           STOP RUN.
