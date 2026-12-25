      *>--- conformance-case
      *> id: 2002-RV-15_80-p2
      *> rules: [2002-RV-15.80-p2, 2014-RV-15.6-T22.86,
      *>    2014-RV-15.92-p2, 2002-RV-15.5-T22.75]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.80 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. WCTYPE.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-STAMP PIC X(21).
000600 01 WS-LEN   PIC 99.
       01  WS-LEN-E PIC Z9.
000700 PROCEDURE DIVISION.
000800     MOVE FUNCTION WHEN-COMPILED TO WS-STAMP
000900     MOVE FUNCTION LENGTH(FUNCTION WHEN-COMPILED) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
001000     DISPLAY WS-LEN-E
001100     IF FUNCTION WHEN-COMPILED(1:8) IS NUMERIC
001200         DISPLAY "DATE PART NUMERIC"
001300     ELSE
001400         DISPLAY "DATE PART NOT NUMERIC"
001500     END-IF
001600     IF WS-STAMP(1:8) IS NUMERIC
001700         DISPLAY "MOVED ALPHANUMERIC OK"
001800     ELSE
001900         DISPLAY "MOVED ALPHANUMERIC BAD"
002000     END-IF
002100     STOP RUN.
