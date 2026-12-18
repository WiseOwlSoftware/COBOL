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
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: What observable behavior, if any,
      *> must a compiler give for a program without an INITIAL clause in
      *> its CD that the MCS schedules, given the 2002 text calls the
      *> results undefined? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDINIT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-COUNT       PIC 9(2) VALUE 3.
000600 01  WS-TOTAL       PIC 9(3) VALUE 0.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     PERFORM WS-COUNT TIMES
001000         ADD 7 TO WS-TOTAL
001100     END-PERFORM
001200     DISPLAY "NOT SCHEDULED BY MCS"
001300     DISPLAY "TOTAL=" WS-TOTAL
001400     STOP RUN.
