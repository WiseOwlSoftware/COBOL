      *>--- conformance-case
      *> id: picture_p_beside_an_editing_sign
      *> rules: [2002-SR-13.16.38.2-12, 2014-SR-13.18.40.2-13,
      *>    SR-13.18.40.3-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR16 (§2014:13.18.40.2 SR13, §2002:13.16.38.2
      *> SR12): "The symbol 'P' may appear only as a continuous string
      *> of 'P's in the leftmost or rightmost digit positions in
      *> character-string-1."
      *> The symbol - is no digit position. In 99PP- the string of P
      *> has the rightmost digit positions though - follows it; in
      *> -PP99 it has the leftmost ones though - precedes it. The table
      *> of the order of precedence permits both.
      *> A: the assumed decimal point is to the right of the P's, so
      *> 1200 is the digits 12; -1200 gives 12- and 1200 gives 12 and a
      *> space. B: the point is to the left of the P's, so .0012 is the
      *> digits 12.
      *> Fails if P has to stand at an end of the character-string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310PS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99PP-.
       01  B PIC -PP99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -1200 TO A.
           DISPLAY "[" A "]".
           MOVE 1200 TO A.
           DISPLAY "[" A "]".
           MOVE -.0012 TO B.
           DISPLAY "[" B "]".
           MOVE .0012 TO B.
           DISPLAY "[" B "]".
           STOP RUN.
