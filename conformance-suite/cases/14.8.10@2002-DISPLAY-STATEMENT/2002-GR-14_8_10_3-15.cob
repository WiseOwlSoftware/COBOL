      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-15
      *> rules: [2002-GR-14.8.10.3-15]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR15 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR15: If the COLUMN phrase is not specified, the
      *> screen record starts in column 1. Its effect is on the terminal
      *> screen; the expected lines never show where HELLO starts; what
      *> the text leaves to the implementor, which this test does not
      *> show: B.3: 'the screen section, the screen format of the ACCEPT
      *> statement, and the screen format of the DISPLAY statement are
      *> dependent on the functionality of the processor'. Screen
      *> placement and how it mixes with line output are left open
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> The program applies only to an implementation that claims
      *> the screen facility: "the screen section, the screen format
      *> of the ACCEPT statement, and the screen format of the
      *> DISPLAY statement are dependent on the functionality of the
      *> processor" (§2002:B.3 item 1), which `requires` names. The
      *> .out is what such an implementation displays. One that does
      *> not claim it may refuse the program, as WiseOwl COBOL does
      *> with COBOL1560 and COBOL1707, and both are right.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DSPCOL1.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-LINE    PIC 9(2) VALUE 1.
000600 01  WS-FLAG    PIC X VALUE "N".
000700 SCREEN SECTION.
000800 01  SCR-REC.
000900     05  LINE 1 COLUMN 1 VALUE "HELLO".
001000 PROCEDURE DIVISION.
001100 MAIN-PARA.
001200     IF WS-FLAG = "Y"
001300         DISPLAY SCR-REC AT LINE WS-LINE
001400         END-DISPLAY
001500     END-IF
001600     DISPLAY "SCREEN FORMAT WITHOUT COLUMN ACCEPTED"
001700     DISPLAY "DONE"
001800     STOP RUN.
