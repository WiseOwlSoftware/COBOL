      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-11
      *> rules: [2002-GR-14.8.10.3-11]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR11 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR11: "Column and line number positions are
      *> specified in terms of alphanumeric character positions" governs
      *> only where a screen item lands on the terminal; DISPLAY SCR is
      *> never run; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 1: "the screen section, ... and
      *> the screen format of the DISPLAY statement are dependent on the
      *> functionality of the processor". Where a screen item appears on
      *> the terminal is open, so no portable output shows GR11 (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1);
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The program applies only to an implementation that claims
      *> the screen facility: "the screen section, the screen format
      *> of the ACCEPT statement, and the screen format of the
      *> DISPLAY statement are dependent on the functionality of the
      *> processor" (§2002:B.3 item 1), which `requires` names. The
      *> .out is what such an implementation displays. One that does
      *> not claim it may refuse the program, as WiseOwl COBOL does
      *> with COBOL1560 and COBOL1707, and both are right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TXT            PIC X(2) VALUE "AB".
       01  FLG            PIC 9 VALUE 0.
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 3 PIC X(2) FROM TXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FLG = 1
               DISPLAY SCR
           END-IF
           DISPLAY "DONE"
           STOP RUN.
