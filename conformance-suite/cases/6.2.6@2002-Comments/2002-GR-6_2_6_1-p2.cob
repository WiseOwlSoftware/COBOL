      *>--- conformance-case
      *> id: 2002-GR-6_2_6_1-p2
      *> rules: [2002-GR-6.2.6.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.6.1 p2 (Comments). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Since the 2002 text leaves listing production and form to the
      *> implementor, what observable program outcome could show that
      *> '/' ejects a page and '*' does not? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
