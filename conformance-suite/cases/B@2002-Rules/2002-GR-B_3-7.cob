      *>--- conformance-case
      *> id: 2002-GR-B_3-7
      *> rules: [2002-GR-B.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.3 GR7 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> the review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test IMPLEMENTOR: B.3 item 7: "If
      *> positioning is not applicable on the hardware device, the
      *> operating system will ignore the positioning specified or
      *> implied by the DISPLAY statement."; what the text leaves to the
      *> implementor, which this test does not show: B.3 lists this as
      *> processor-dependent: whether DISPLAY positioning applies or is
      *> ignored depends on the hardware device. No portable output can
      *> show it. Also, the test DISPLAYs unedited numeric WS-N, whose
      *> device form is the implementor's (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-7); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POSDISP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC X(5) VALUE "HELLO".
       01  WS-N        PIC 9(3) VALUE 42.
       01  WS-E        PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-N TO WS-E
           DISPLAY "LINE ONE"
           DISPLAY WS-A " WORLD"
           DISPLAY "N=" WS-E
           DISPLAY "DONE"
           STOP RUN.
