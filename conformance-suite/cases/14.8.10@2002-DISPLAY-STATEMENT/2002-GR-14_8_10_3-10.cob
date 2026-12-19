      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-10
      *> rules: [2002-GR-14.8.10.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR10 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR10: If vertical positioning is not applicable on
      *> the hardware device, the vertical positioning shall be ignored;
      *> what the text leaves to the implementor, which this test does
      *> not show: GR7 leaves the standard display device to the
      *> implementor. B.3 item 7 makes positioning processor-dependent:
      *> "If positioning is not applicable on the hardware device, the
      *> operating system will ignore the positioning" (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-7); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPVPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TEXT PIC X(5) VALUE "LINE2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-TEXT
           STOP RUN.
