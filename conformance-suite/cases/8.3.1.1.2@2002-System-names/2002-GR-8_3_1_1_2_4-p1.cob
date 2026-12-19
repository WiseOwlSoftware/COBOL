      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2_4-p1
      *> rules: [2002-GR-8.3.1.1.2.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2.4 p1 (System-names). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 8.3.1.1.2.4: "A device-name identifies an
      *> input-output device." The test names no device-name, and it
      *> DISPLAYs the unedited numeric WS-COUNT; what the text leaves to
      *> the implementor, which this test does not show: Device-names
      *> are system-names whose spelling and meaning are the
      *> implementor's (8.3.1.1.2.4, "identifies an input-output
      *> device"). No portable program can name one or show what it maps
      *> to; only DISPLAY without UPON, to the implementor's device, is
      *> portable; by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DEVNAME.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 DATA DIVISION.
000600 WORKING-STORAGE SECTION.
000700 01 WS-COUNT PIC 9 VALUE 0.
000800 01 WS-ED    PIC Z9.
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     ADD 2 TO WS-COUNT
001200     MOVE WS-COUNT TO WS-ED
001300     DISPLAY "DEVICE OUTPUT " WS-ED
001400     DISPLAY "END"
001500     STOP RUN.
