      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_13
      *> rules: [2002-GR-C.2.1-T1.13, 2014-GR-B.3.1-T1.25]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 13 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. TELUGU1.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 అక PIC X(2) VALUE "OK".
000600 PROCEDURE DIVISION.
000700     DISPLAY అక.
000800     STOP RUN.
