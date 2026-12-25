      *>--- conformance-case
      *> id: pb8165_decimal_point_ends_editing_strings
      *> rules: [GR-13.18.40.5-6, GR-13.18.40.5-7,
      *>    1985-GR-VI.5.9.5-7, 1985-GR-VI.5.9.5-8,
      *>    2002-GR-13.16.38.4-6, 2002-GR-13.16.38.4-7,
      *>    2014-GR-13.18.40.4-6, 2014-GR-13.18.40.4-7,
      *>    SR-13.18.40.6-p6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB8165. The decimal point position ends zero
      *> suppression and floating insertion, wherever it stands: at V,
      *> left of a leading P, right of a trailing P.
      *> ISO 2014 13.18.40.4 GR6 a) and GR7 a) (2002 13.16.38.4, 2023
      *> 13.18.40.5; 1985 VI.5.9.5 GR7 and GR8 say the same): the
      *> replacement stops at the first nonzero digit, the first
      *> position outside the string or "the decimal point position".
      *> GR6 b) and GR7 b): with every numeric position in the string
      *> and a value that is not zero, "the result is the same as if"
      *> the editing "were defined only to the left of the decimal
      *> point position"; a zero value gives all spaces, or asterisks.
      *> 2014 13.18.40.3 GR13, P: the point is "to the left of the
      *> string of 'P's if they indicate the leftmost digit positions".
      *> So nothing of PZZ is suppressed (no digit position is left of
      *> its point), and the '$' of $VB$ stands before the point, never
      *> on the 'B' after it.
      *> LINE 1, small values:
      *>   A PZZ .004 "04"        B P** .004 "04"
      *>   C +PZZ -.004 "-04"     D VPPZBZ .0004 "0 4"
      *>   E ZZPP 500 " 5"        F $VB$ .4 "$ 4"
      *>   G --V/- -.4 " -/4"     H $$VB9 .4 " $ 4"
      *>   I +VB+ .4 "+ 4"        J PZZCR -.004 "04CR"
      *> LINE 2, zero: spaces, B asterisks, H (a 9 is no part of the
      *>   string) " $ 0"; the fixed + and CR of C and J are spaces too.
      *> LINE 3, digits left of the point or no zero to suppress:
      *>   A .034 "34", B .04 "40", D .0034 "3 4", E 4500 "45",
      *>   G -1.4 "-1/4", H 1.4 "$1 4".
      *> LINE 4 on: the items of line 1 moved to a numeric item give
      *>   their values back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8165PT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC PZZ.
       01  B  PIC P**.
       01  C  PIC +PZZ.
       01  D  PIC VPPZBZ.
       01  E  PIC ZZPP.
       01  F  PIC $VB$.
       01  G  PIC --V/-.
       01  H  PIC $$VB9.
       01  I  PIC +VB+.
       01  J  PIC PZZCR.
       01  N  PIC S9(4)V9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM SMALL-VALUES.
           PERFORM SHOW-ALL.
           MOVE 0 TO A B C D E F G H I J.
           PERFORM SHOW-ALL.
           MOVE 0.034 TO A.
           MOVE 0.04 TO B.
           MOVE 0.0034 TO D.
           MOVE 4500 TO E.
           MOVE -1.4 TO G.
           MOVE 1.4 TO H.
           DISPLAY "[" A "][" B "][" D "][" E "][" G "][" H "]".
           PERFORM SMALL-VALUES.
           MOVE A TO N.
           IF N = 0.004 DISPLAY "A OK" ELSE DISPLAY "A WRONG".
           MOVE B TO N.
           IF N = 0.004 DISPLAY "B OK" ELSE DISPLAY "B WRONG".
           MOVE C TO N.
           IF N = -0.004 DISPLAY "C OK" ELSE DISPLAY "C WRONG".
           MOVE D TO N.
           IF N = 0.0004 DISPLAY "D OK" ELSE DISPLAY "D WRONG".
           MOVE E TO N.
           IF N = 500 DISPLAY "E OK" ELSE DISPLAY "E WRONG".
           MOVE F TO N.
           IF N = 0.4 DISPLAY "F OK" ELSE DISPLAY "F WRONG".
           MOVE G TO N.
           IF N = -0.4 DISPLAY "G OK" ELSE DISPLAY "G WRONG".
           MOVE H TO N.
           IF N = 0.4 DISPLAY "H OK" ELSE DISPLAY "H WRONG".
           MOVE I TO N.
           IF N = 0.4 DISPLAY "I OK" ELSE DISPLAY "I WRONG".
           MOVE J TO N.
           IF N = -0.004 DISPLAY "J OK" ELSE DISPLAY "J WRONG".
           STOP RUN.
       SMALL-VALUES.
           MOVE 0.004 TO A B.
           MOVE -0.004 TO C J.
           MOVE 0.0004 TO D.
           MOVE 500 TO E.
           MOVE 0.4 TO F H I.
           MOVE -0.4 TO G.
       SHOW-ALL.
           DISPLAY "[" A "][" B "][" C "][" D "][" E "][" F
               "][" G "][" H "][" I "][" J "]".
