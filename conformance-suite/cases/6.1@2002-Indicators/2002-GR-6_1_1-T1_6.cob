      *>--- conformance-case
      *> id: 2002-GR-6_1_1-T1_6
      *> rules: [2002-GR-6.1.1-T1.6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1.1 Table 1 row 6 (Indicators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. IND6.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-A PIC X(6) VALUE "SOURCE".
000600 PROCEDURE DIVISION.
000700     DISPLAY WS-A.
000800*    DISPLAY "COMMENT".
000900     DISPLAY "LINE 2".
001000     STOP RUN.
