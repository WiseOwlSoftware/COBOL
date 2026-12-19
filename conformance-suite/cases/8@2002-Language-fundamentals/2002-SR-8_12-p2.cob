      *>--- conformance-case
      *> id: 2002-SR-8_12-p2
      *> rules: [2002-SR-8.12-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.12 p2 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. EXCDIR.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NUM PIC 9(3) VALUE 5.
       01  WS-NUM-E PIC ZZ9.
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800 >>TURN EC-SIZE CHECKING ON
000900     ADD 1 TO WS-NUM
001000     DISPLAY "TURN ACCEPTED"
           MOVE WS-NUM TO WS-NUM-E
001100     DISPLAY WS-NUM-E
001200     STOP RUN.
