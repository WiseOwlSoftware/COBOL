      *>--- conformance-case
      *> id: SR-14_2_2-4
      *> rules: [SR-14.2.2-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR4 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MAINPROG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-RESULT PIC 9(4) VALUE ZERO.
       01  WS-RESULT-E PIC ZZZ9.
000600 PROCEDURE DIVISION.
000700     CALL "SUBPROG" RETURNING WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
000800     DISPLAY "RESULT=" WS-RESULT-E
000900     STOP RUN.
001000 IDENTIFICATION DIVISION.
001100 PROGRAM-ID. SUBPROG.
001200 DATA DIVISION.
001300 LINKAGE SECTION.
001400 01 LS-RESULT PIC 9(4).
001500 PROCEDURE DIVISION RETURNING LS-RESULT.
001600     MOVE 42 TO LS-RESULT
001700     GOBACK.
001800 END PROGRAM SUBPROG.
001900 END PROGRAM MAINPROG.
