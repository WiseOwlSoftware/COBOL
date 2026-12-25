      *>--- conformance-case
      *> id: SR-6_3_4-1
      *> rules: [SR-6.3.4-1, GR-6.2.2-T1.1, GR-6.2.2-T1.2, SR-6.3.1-p2,
      *>    SR-6.3.1-p3, SR-6.3.1-p7, GR-6.3.7.1-p2, SR-6.3.7.1-p3,
      *>    SR-6.3.1-p6, SR-6.3.7.1-p1, SR-6.3.7.2-p1, SR-6.2.2-p1,
      *>    GR-6.3.3-p1, GR-6.2.2-p2, GR-6.2.1-p1, SR-6.3.1-p1,
      *>    2014-SR-6.3.6-p1, 2014-SR-6.3-p2, 2014-SR-6.3-p3,
      *>    2014-SR-6.3-p6, 2014-SR-6.3-p7, 2014-SR-6.3.3-1,
      *>    2014-GR-6.2.1-T1.1, 2014-GR-6.2.1-T1.2, 2014-SR-6.3.6.1-p1,
      *>    2014-SR-6.2.1-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:6.3.4 SR1 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CMTTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-X PIC 9 VALUE 1.
       01  WS-X-E PIC X.
000600 PROCEDURE DIVISION.
000700*    MOVE 2 TO WS-X
000750* IT'S AN UNBALANCED " QUOTE ' AND ODD TEXT .,;: )(
           MOVE WS-X TO WS-X-E
000800     DISPLAY "X=" WS-X-E
000900/    DISPLAY "WRONG"
001000*    MOVE 3 TO WS-X
           MOVE WS-X TO WS-X-E
001100     DISPLAY "END X=" WS-X-E
001200     STOP RUN.
