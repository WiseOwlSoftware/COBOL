      *>--- conformance-case
      *> id: 2002-GR-7_2_15_2-4
      *> rules: [2002-GR-7.2.15.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.15.2 GR4 (LISTING directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 standard define any observable form of
      *> the listing (content, format, whether it is produced at all)
      *> against which LISTING OFF/ON suppression could be checked, or
      *> is the listing left to the implementor? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LISTTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC X(5) VALUE "ALPHA".
000600 01 WS-B PIC X(4) VALUE SPACES.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900       >>LISTING OFF
001000     DISPLAY WS-A
001100     MOVE "BETA" TO WS-B
001200       >>LISTING OFF
001300     DISPLAY WS-B
001400       >>LISTING ON
001500     DISPLAY "GAMMA"
001600     STOP RUN.
