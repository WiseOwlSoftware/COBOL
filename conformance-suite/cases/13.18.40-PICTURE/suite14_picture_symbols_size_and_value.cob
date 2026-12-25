      *>--- conformance-case
      *> id: suite14_picture_symbols_size_and_value
      *> rules: [GR-13.18.40.4-14, 2014-GR-13.18.40.3-13,
      *>    2002-GR-13.16.38.3-13, GR-13.18.40.4-11,
      *>    2002-GR-13.16.38.3-4, 2014-GR-13.18.40.3-4, GR-13.18.40.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> C: CR takes two positions too, and is spaces for a positive
      *> value.
      *> The second 12300/ is E moved to the numeric-edited NE directly:
      *> the digits of the symbols P are zeros for that receiver too.
      *> A of A1 "shall contain any character from the computer's
      *> alphanumeric character set": a?1 is held as it is.
      *> §2014:13.18.40.3 GR13: "The symbol 'P' is not counted in the
      *> size of the item, but each symbol 'P' is counted in the maximum
      *> number of digit positions."
      *> P is not counted in the size and stands for a zero digit where
      *> the algebraic value is used: a numeric receiver, a comparison,
      *> an addition and the de-editing of a numeric-edited sender take
      *> 12000, 0.0034 and 12300. A group operation takes the stored
      *> characters only. DB takes two positions and is spaces for a
      *> positive value; S is not counted unless the SIGN clause has
      *> SEPARATE; each 1 is one boolean position.
      *> R1: the V of 99V stands to the right of the rightmost digit
      *> position, where "the symbol 'V' is redundant" (§2023:13.18.40.4
      *> GR14): R1 is a legal item of 2 positions with the value 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WJ1M439.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 P1 PIC 99PPP VALUE 12000.
       01 H.
          05 V1 PIC VPP99 VALUE 0.0034.
       01 E PIC ZZ9PP.
       01 N PIC 9(5).
       01 NE PIC 9(5)/.
       01 ND PIC 9.9(5).
       01 D PIC 999DB.
       01 C PIC 999CR.
       01 S1 PIC S99.
       01 S2 PIC S99 SIGN IS LEADING SEPARATE.
       01 B1 PIC 1(3) VALUE B"101".
       01 A1 PIC A(3).
       01 R1 PIC 99V VALUE 12.
       01 L PIC 9/.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY G H
           IF P1 = 12000 DISPLAY "COMPARED" END-IF
           IF V1 = 0.0034 DISPLAY "FRACTION" END-IF
           ADD 1000 TO P1
           DISPLAY G
           MOVE V1 TO ND
           DISPLAY ND
           MOVE 12345 TO E
           DISPLAY E
           MOVE E TO N
           MOVE N TO NE
           DISPLAY NE
           MOVE 0 TO NE
           MOVE E TO NE
           DISPLAY NE
           MOVE -5 TO D
           DISPLAY D
           MOVE 5 TO D
           DISPLAY D "."
           MOVE -5 TO C
           DISPLAY C
           MOVE 5 TO C
           DISPLAY C "."
           MOVE FUNCTION LENGTH(S1) TO L
           DISPLAY L
           MOVE FUNCTION LENGTH(S2) TO L
           DISPLAY L
           MOVE FUNCTION LENGTH(P1) TO L
           DISPLAY L
           MOVE FUNCTION LENGTH(B1) TO L
           DISPLAY L
           MOVE "a?1" TO G
           MOVE "a?1" TO A1
           DISPLAY A1
           MOVE "XYZ" TO A1
           DISPLAY A1
           MOVE FUNCTION LENGTH(R1) TO L
           DISPLAY L
           IF R1 = 12 DISPLAY "REDUNDANT" END-IF
           STOP RUN.
