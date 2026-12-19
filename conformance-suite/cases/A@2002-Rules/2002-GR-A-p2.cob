      *>--- conformance-case
      *> id: 2002-GR-A-p2
      *> rules: [2002-GR-A-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A p2 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test IMPLEMENTOR: The communications
      *> facility is an optional element in this International Standard;
      *> it is an obsolete element; what the text leaves to the
      *> implementor, which this test does not show: 'The communications
      *> facility is an optional element' and 3.1 'Annex A ... is
      *> optional' leave open whether CD, SEND, RECEIVE etc. exist at
      *> all. Only a program using no communication language runs
      *> everywhere; also DISPLAY WS-NUM shows an unedited numeric; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. NOCOMM.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-MSG PIC X(10) VALUE SPACES.
000600 01 WS-NUM PIC 9(3) VALUE 7.
000700 01 WS-EDT PIC -(3)9.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     MOVE "NO CD USED" TO WS-MSG
001100     ADD 5 TO WS-NUM
001200     MOVE WS-NUM TO WS-EDT
001300     DISPLAY WS-MSG
001400     DISPLAY WS-EDT
001500     STOP RUN.
