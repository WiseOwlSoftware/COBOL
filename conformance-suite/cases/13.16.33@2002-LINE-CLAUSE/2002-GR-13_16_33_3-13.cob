      *>--- conformance-case
      *> id: 2002-GR-13_16_33_3-13
      *> rules: [2002-GR-13.16.33.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.33.3 GR13 (LINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text define any outcome observable
      *> without a terminal, such as a value a program can DISPLAY, by
      *> which a run shows the line assumed for a screen item that omits
      *> the LINE clause? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LINEOMIT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC X(2) VALUE "CD".
000600 SCREEN SECTION.
000700 01 SCR.
000800    05 S1 COLUMN 1 VALUE "AB".
000900    05 S2 COLUMN 10 PIC X(2) FROM WS-A.
001000    05 S3 COLUMN 20 VALUE "EF".
001100 PROCEDURE DIVISION.
001200 MAIN-PARA.
001300     DISPLAY "S1 ASSUMED LINE 1"
001400     DISPLAY "S2 ASSUMED LINE OF S1"
001500     DISPLAY "S3 ASSUMED LINE OF S2"
001600     DISPLAY WS-A
001700     STOP RUN.
