      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-13
      *> rules: [2002-GR-14.8.10.3-13]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR13 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR13: LINE and COLUMN phrases give the position on
      *> the terminal display screen at which the screen record ... is
      *> to start; only a screen shows it, not lines written by DISPLAY;
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3 item 1: 'the screen section ... and the screen
      *> format of the DISPLAY statement are dependent on the
      *> functionality of the processor'. How the screen is drawn, and
      *> what later line DISPLAYs output, is open (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The program applies only to an implementation that claims
      *> the screen facility: "the screen section, the screen format
      *> of the ACCEPT statement, and the screen format of the
      *> DISPLAY statement are dependent on the functionality of the
      *> processor" (§2002:B.3 item 1), which `requires` names. The
      *> .out is what such an implementation displays. One that does
      *> not claim it may refuse the program, as WiseOwl COBOL does
      *> with COBOL1560 and COBOL1707, and both are right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L       PIC 99 VALUE 3.
       01  C       PIC 99 VALUE 5.
       01  F       PIC X VALUE "N".
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 1 VALUE "HI".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF F = "Y"
               DISPLAY SCR AT LINE NUMBER L COLUMN NUMBER C
               END-DISPLAY
           END-IF
           DISPLAY "SCREEN FORM ACCEPTED"
           STOP RUN.
