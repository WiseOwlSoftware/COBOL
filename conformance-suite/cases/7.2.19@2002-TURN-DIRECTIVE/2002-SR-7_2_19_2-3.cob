      *>--- conformance-case
      *> id: 2002-SR-7_2_19_2-3
      *> rules: [2002-SR-7.2.19.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.19.2 SR3 (TURN directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. TURNONCE.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NUM PIC 9 VALUE 1.
000600 01 WS-TAB.
000700    05 WS-ELT PIC X OCCURS 3 TIMES.
000800 01 WS-IDX PIC 9 VALUE 2.
       01  WS-NUM-E PIC X.
000900 PROCEDURE DIVISION.
001000       >>TURN EC-SIZE EC-BOUND-SUBSCRIPT CHECKING ON
001100 MAIN-PARA.
001200     MOVE "ABC" TO WS-TAB
001300     COMPUTE WS-NUM = WS-NUM + 2
           MOVE WS-NUM TO WS-NUM-E
001400     DISPLAY WS-NUM-E
001500     DISPLAY WS-ELT (WS-IDX)
001600     DISPLAY "OK"
001700     STOP RUN.
