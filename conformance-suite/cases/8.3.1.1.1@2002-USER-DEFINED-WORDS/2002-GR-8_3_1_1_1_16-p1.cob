      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_16-p1
      *> rules: [2002-GR-8.3.1.1.1.16-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.16 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: A mnemonic-name identifies an implementor-named
      *> device-name, feature-name, or switch-name. This relationship is
      *> established in the SPECIAL-NAMES paragraph; what the text
      *> leaves to the implementor, which this test does not show:
      *> 'implementor-named device-name, feature-name, or switch-name':
      *> every mnemonic-name rests on an implementor-name (SYSOUT here)
      *> that a 2002 compiler need not define, and DISPLAY UPON's device
      *> is implementor's; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNEMTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COUNT PIC 9 VALUE 3.
       01  WS-EDIT  PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "MNEMONIC USED"
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-EDIT
           DISPLAY "COUNT " WS-EDIT
           STOP RUN.
