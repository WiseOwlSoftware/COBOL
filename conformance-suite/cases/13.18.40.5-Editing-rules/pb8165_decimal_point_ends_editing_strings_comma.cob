      *>--- conformance-case
      *> id: pb8165_decimal_point_ends_editing_strings_comma
      *> rules: [GR-13.18.40.5-6, GR-13.18.40.5-7, 1985-GR-VI.5.9.5-7,
      *>    1985-GR-VI.5.9.5-8, 2002-GR-13.16.38.4-6,
      *>    2002-GR-13.16.38.4-7, 2014-GR-13.18.40.4-6,
      *>    2014-GR-13.18.40.4-7, SR-13.18.40.3-13,
      *>    2014-SR-13.18.40.2-10, 2002-SR-13.16.38.2-11]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB8165, under DECIMAL-POINT IS COMMA: "the symbol comma
      *> is the decimal separator and the symbol period is the grouping
      *> separator" (2014 13.18.40.2 SR10, 2023 13.18.40.3 SR13; 1985
      *> VI.5.9.4, symbol '.'). The comma, V and P each give the decimal
      *> point position that ends the string (2014 13.18.40.4 GR6, GR7);
      *> the period is a simple insertion symbol, part of a string it is
      *> embedded in.
      *>   A $.$$$,B$  0,4  : three zero integer digits, so '$' stands
      *>               before the comma: four spaces, "$, 4"; 0: spaces.
      *>   B Z.ZZVBZ   0,4  : five spaces (four suppressed positions and
      *>               the B) and "4"; 0: spaces.
      *>   C PZ.Z      0,004: the period is right of the point: "0.4".
      *>   D $V.$      0,4  : "$.4".
      *>   E *.**V.*   0,4  : "****.4"; 0: six asterisks.
      *> B holds 3 integer digits: 1023,4 leaves 023,4, "  23 4" (the
      *> first Z and the period after it suppressed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8165CM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC $.$$$,B$.
       01  B  PIC Z.ZZVBZ.
       01  C  PIC PZ.Z.
       01  D  PIC $V.$.
       01  E  PIC *.**V.*.
       01  N  PIC S9(4)V9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0,4 TO A B D E.
           MOVE 0,004 TO C.
           PERFORM SHOW-ALL.
           MOVE A TO N.
           IF N = 0,4 DISPLAY "A OK" ELSE DISPLAY "A WRONG".
           MOVE C TO N.
           IF N = 0,004 DISPLAY "C OK" ELSE DISPLAY "C WRONG".
           MOVE D TO N.
           IF N = 0,4 DISPLAY "D OK" ELSE DISPLAY "D WRONG".
           MOVE 0 TO A B C D E.
           PERFORM SHOW-ALL.
           MOVE 1023,4 TO B.
           DISPLAY "[" B "]".
           STOP RUN.
       SHOW-ALL.
           DISPLAY "[" A "][" B "][" C "][" D "][" E "]".
