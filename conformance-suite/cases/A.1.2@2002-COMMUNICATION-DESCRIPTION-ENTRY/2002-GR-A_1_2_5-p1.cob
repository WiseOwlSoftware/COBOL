      *>--- conformance-case
      *> id: 2002-GR-A_1_2_5-p1
      *> rules: [2002-GR-A.1.2.5-p1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.5 p1 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table A.2 gives the possible content of
      *> data-name-4 (ERROR KEY) of a format 2 output CD after SEND,
      *> PURGE, ENABLE OUTPUT or DISABLE OUTPUT; the test declares no CD
      *> and runs none; what the text leaves to the implementor, which
      *> this test does not show: Annex A, the communication facility,
      *> is optional, so a compiler may refuse the CD entry. Error key
      *> values are set by the MCS from destinations 'previously known
      *> to the MCS', which the 2002 text does not define. Only
      *> acceptance of an output CD with ERROR KEY is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ERRKEY.
000300 DATA DIVISION.
000400 COMMUNICATION SECTION.
000500 CD  OUT-CD FOR OUTPUT
000600     DESTINATION COUNT IS OUT-DCOUNT
000700     TEXT LENGTH IS OUT-TLEN
000800     STATUS KEY IS OUT-STATUS
000900     ERROR KEY IS OUT-ERRKEY
001000     SYMBOLIC DESTINATION IS OUT-DEST.
001100 PROCEDURE DIVISION.
001200 MAIN-PARA.
001300     MOVE '0' TO OUT-ERRKEY
001400     DISPLAY 'ERROR KEY ' OUT-ERRKEY
001500     STOP RUN.
