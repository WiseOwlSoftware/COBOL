      *>--- conformance-case
      *> id: 2002-GR-6_2_6_1-p2
      *> rules: [2002-SR-6.2.6.1-p1, 2014-SR-6.3.6.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:6.2.6.1 p1 and §2014:6.3.6.1 p1: "A comment line is
      *> identified by either a fixed comment indicator or a floating
      *> comment indicator." Both fixed indicators, the slant and the
      *> asterisk, make their line a comment, between statements too.
      *> What the two do to a listing is the implementor's to show.
      *> Fails if a line with one of them is refused or executed: the
      *> output then holds OMEGA, SLANT or STAR.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CMTTEST.
000300/ THIS SLANT COMMENT LINE EJECTS A PAGE IN THE SOURCE LISTING
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01 WS-X PIC X(5) VALUE "ALPHA".
000700 PROCEDURE DIVISION.
000800*    MOVE "OMEGA" TO WS-X.
000900     DISPLAY WS-X.
001000/    DISPLAY "SLANT".
001100*    DISPLAY "STAR".
001200     DISPLAY "DONE".
001300     STOP RUN.
