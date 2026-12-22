      *>--- conformance-case
      *> id: pb7860_picture_floating_across_implied_point
      *> rules: [SR-13.18.40.3-29, GR-13.18.40.5-6,
      *>     1985-GR-VI.5.9.5-7, 2002-SR-13.16.38.2-26,
      *>     2002-GR-13.16.38.4-6, 2014-SR-13.18.40.2-27,
      *>     2014-GR-13.18.40.4-6, SR-13.18.40.6-p2,
      *>     SR-13.18.40.6-p6, 1985-SR-VI.5.9.6-p3,
      *>     2002-SR-13.16.38.5-p2, 2002-SR-13.16.38.5-p6,
      *>     2014-SR-13.18.40.5-p2, 2014-SR-13.18.40.5-p6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB7860. A floating insertion string that spans the
      *> implied decimal point with ONE symbol to the right of 'V'.
      *> ISO 1985 VI.5.9.5 GR7, 2002 13.16.38.4 GR6, 2014 13.18.40.4
      *> GR6, 2023 13.18.40.5 GR6: the second way of floating insertion
      *> editing "is to represent all of the numeric character positions
      *> by the same insertion symbol", so the string goes on past the
      *> point, written '.' or implied 'V'; at least one symbol stands
      *> left of the point (2023 13.18.40.3 SR29). When the symbol after
      *> 'V' is read as a string of its own, it is one symbol, no
      *> floating string, and the picture is refused.
      *>
      *> The first symbol holds no digit, each later one holds one, and
      *> 'V' takes no position. The inserted character stands just
      *> before the first nonzero digit or the decimal point position,
      *> whichever comes first; a zero value gives all spaces.
      *> LINE 1 (1.5, and -1.5 in B and P2): both digits show.
      *>   E1 ($V$) holds the digit after the point alone: "$5".
      *>   D: '$' stands in the comma's place, no digit being left of
      *>   it. K: two suppressed digits and the comma before " $15".
      *> LINE 2 (0.5): the unit position is suppressed, '$' stands at
      *>   the position before the point.
      *> LINE 3 (0.04): one digit after the point holds 0, the value
      *>   after truncation is zero, all spaces; J (three digits after
      *>   the point) holds .040 and shows "$040" after its spaces.
      *> LINE 4 (0): all spaces, the fixed '+' and CR included.
      *> LINE 5 (1234.5): the high digits are truncated.
      *> LINE 6: the edited item is moved to a numeric item, which
      *>   takes the value (MOVE, de-editing): 1.5 and -1.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7860FL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC $$V$.
       01  B  PIC --V-.
       01  C  PIC ++V+.
       01  D  PIC $,$V$.
       01  E1 PIC $V$.
       01  G  PIC $$V$,$.
       01  H  PIC +$$V$.
       01  I  PIC $$V$CR.
       01  J  PIC $(4)V$(3).
       01  K  PIC $$,$$$V$.
       01  P2 PIC +(3)V+B+.
       01  N1 PIC S99V99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1.5 TO A C D E1 G H I J K.
           MOVE -1.5 TO B P2.
           PERFORM SHOW-ALL.
           MOVE 0.5 TO A C D E1 G H I J K.
           MOVE -0.5 TO B P2.
           PERFORM SHOW-ALL.
           MOVE 0.04 TO A B C D E1 H I J K.
           MOVE 0 TO G P2.
           PERFORM SHOW-ALL.
           MOVE 0 TO A B C D E1 G H I J K P2.
           PERFORM SHOW-ALL.
           MOVE 1234.5 TO A B C D E1 G H I J K P2.
           PERFORM SHOW-ALL.
           MOVE 1.5 TO A.
           MOVE A TO N1.
           IF N1 = 1.5 DISPLAY "A=1.5" ELSE DISPLAY "A WRONG".
           MOVE -1.5 TO B.
           MOVE B TO N1.
           IF N1 = -1.5 DISPLAY "B=-1.5" ELSE DISPLAY "B WRONG".
           STOP RUN.
       SHOW-ALL.
           DISPLAY "[" A "][" B "][" C "][" D "][" E1 "][" G
               "][" H "][" I "][" J "][" K "][" P2 "]".
