      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-10
      *> rules: [2002-SR-13.16.36.2-10, 2014-SR-13.18.38.2-11,
      *>    SR-13.18.38.3-11]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> NO COMPILER HAS CONFIRMED THIS TEST: WiseOwl COBOL does not
      *> claim the screen facility, and GnuCOBOL refuses OCCURS there
      *> (kb/Work PB9066). Its source is derived from the text alone.
      *> SR13 of §2002:13.16.33.2 (LINE) and of §2002:13.16.14.2
      *> (COLUMN) forbid PLUS on the first elementary item of a screen
      *> record, so an item with an absolute LINE and COLUMN comes
      *> first. §2002:13.16.36.2 SR10 (OCCURS clause). An output test:
      *> the program must translate and run at 2002 where the
      *> implementor supports the screen facility, the optional module
      *> A.4.2, and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test IMPLEMENTOR: SR10: An OCCURS clause
      *> specified in a screen description entry shall be a format 1
      *> OCCURS clause without any optional phrases. S-ROW OCCURS 3
      *> TIMES is that form; what the text leaves to the implementor,
      *> which this test does not show: B.3 item 1: 'the screen section
      *> ... dependent on the functionality of the processor' leaves
      *> open whether a processor supports screen entries at all. The
      *> earlier test also displayed an unedited numeric item, whose
      *> form the implementor picks (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SCROCC.
000300 DATA DIVISION.
000400 SCREEN SECTION.
000500 01 S1.
000550    05 LINE 1 COLUMN 1 VALUE "H".
000600    05 S-ROW OCCURS 3 TIMES.
000700       10 LINE PLUS 1 COLUMN 1 VALUE "ROW".
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     DISPLAY "SCREEN OCCURS OK"
001100     STOP RUN.
