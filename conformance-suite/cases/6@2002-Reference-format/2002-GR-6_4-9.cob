      *>--- conformance-case
      *> id: 2002-GR-6_4-9
      *> rules: [2002-GR-6.4-9, 2014-GR-6.5-8]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.4 GR9 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FLTCONT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-X PIC X(8) VALUE "AB  "-
000600                           "CD12".
000700 PROCEDURE DIVISION.
000800     DISPLAY "[" WS-X "]".
000900     DISPLAY "HEL"-
001000             "LO WORLD".
001100     STOP RUN.
