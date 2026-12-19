      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-7
      *> rules: [2002-GR-A.1.2.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR7 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: A.1.2.3 GR7: 'If the MCS attempts to schedule
      *> a program lacking an INITIAL clause, the results are
      *> undefined.' A program can show nothing portable of this effect;
      *> what the text leaves to the implementor, which this test does
      *> not show: GR7 'the results are undefined' leaves open what
      *> happens when the MCS schedules a program with no INITIAL
      *> clause. The communication facility of Annex A is optional, so
      *> no CD entry need be accepted. The test also DISPLAYs unedited
      *> numeric WS-TOTAL (undefined: §2002:B.2 item 7); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDINIT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-COUNT       PIC 9(2) VALUE 3.
000600 01  WS-TOTAL       PIC 9(3) VALUE 0.
000700 01  WS-TOTAL-ED    PIC ZZ9.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     PERFORM WS-COUNT TIMES
001100         ADD 7 TO WS-TOTAL
001200     END-PERFORM
001300     MOVE WS-TOTAL TO WS-TOTAL-ED
001400     DISPLAY "NOT SCHEDULED BY MCS"
001500     DISPLAY "TOTAL=" WS-TOTAL-ED
001600     STOP RUN.
