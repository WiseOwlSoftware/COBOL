      *>--- conformance-case
      *> id: 2002-GR-14_8_19_3-5
      *> rules: [2002-GR-14.8.19.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.19.3 GR5 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. INITFIL.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 G.
000600    05 A PIC X(3) VALUE "ABC".
000700    05 FILLER PIC X(3) VALUE "XYZ".
000800    05 N PIC 9(2) VALUE 42.
000900    05 R REDEFINES N PIC X(2).
001000 PROCEDURE DIVISION.
001100     INITIALIZE G.
001200     DISPLAY "[" G "]".
001300     INITIALIZE G WITH FILLER.
001400     DISPLAY "[" G "]".
001500     STOP RUN.
