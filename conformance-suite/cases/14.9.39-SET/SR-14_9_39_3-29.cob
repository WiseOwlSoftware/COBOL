      *>--- conformance-case
      *> id: SR-14_9_39_3-29
      *> rules: [SR-14.9.39.3-29]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR29 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SETCAP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 TBL.
000600    05 ELEM PIC X(3)
000700       OCCURS DYNAMIC CAPACITY IN TBL-CAP FROM 1 TO 10.
000800 01 SHOW-CAP PIC 99.
       01  SHOW-CAP-E PIC Z9.
000900 PROCEDURE DIVISION.
001000     SET TBL-CAP TO 3
001100     MOVE TBL-CAP TO SHOW-CAP
           MOVE SHOW-CAP TO SHOW-CAP-E
001200     DISPLAY SHOW-CAP-E
001300     MOVE "ABC" TO ELEM (3)
001400     DISPLAY ELEM (3)
001500     STOP RUN.
