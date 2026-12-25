      *>--- conformance-case
      *> id: 2002-GR-7_2_15_2-4
      *> rules: [2002-GR-7.2.15.2-1, 2014-GR-7.3.16.2-1, 2002-GR-10-p1,
      *>    2014-GR-10.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.15.2 GR1 and §2014:7.3.16.2 GR1: "If the compiler
      *> does not produce a source listing, the LISTING directive shall
      *> be ignored."
      *> The LISTING directives act on a listing alone, and without a
      *> listing they are ignored: the lines after LISTING OFF are part
      *> of the program.
      *> Fails if a line after LISTING OFF is left out of the program,
      *> or if a second LISTING OFF is refused.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LISTTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC X(5) VALUE "ALPHA".
000600 01 WS-B PIC X(4) VALUE SPACES.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900       >>LISTING OFF
001000     DISPLAY WS-A
001100     MOVE "BETA" TO WS-B
001200       >>LISTING OFF
001300     DISPLAY WS-B
001400       >>LISTING ON
001500     DISPLAY "GAMMA"
001600     STOP RUN.
