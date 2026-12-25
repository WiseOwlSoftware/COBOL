      *>--- conformance-case
      *> id: move_national_literal_integer_and_edited_space_fill
      *> rules: [GR-14.9.25.4-6, 2014-GR-14.9.24.3-6,
      *>    2002-GR-14.8.24.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.4 GR6 a (§2014:14.9.24.3 GR6 a, §2002:14.8.24.3
      *> GR4 a): "When an alphanumeric, alphanumeric-edited, national,
      *> or national-edited data item is a receiving operand, alignment
      *> and any necessary space filling shall take place". A is moved
      *> to pictures of three characters and a slash: the A stands at
      *> the left, the slash is inserted at its place, and the two
      *> characters that the literal does not give are spaces.
      *> GR6 d 3: "When the sending operand is described as
      *> alphanumeric or national, the sending operand is treated as if
      *> it were an unsigned integer of category numeric"; of a literal
      *> "the number of digits is the same as the number of characters
      *> in the literal". N"45" is 45, aligned at the right with zero
      *> fill: 045. N"12345" is 12345, and the three low digits stay:
      *> 345.
      *> Fails if a national literal is aligned at the left like text
      *> (45 and a space, or 123), or if an edited receiver keeps its
      *> old characters where the sender gives none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVNLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AE PIC X/XX VALUE "Q/QQ".
       01  NE PIC N/NN VALUE N"Q/QQ".
       01  I  PIC 9(3) VALUE 777.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO AE.
           DISPLAY "[" AE "]".
           MOVE N"A" TO NE.
           IF NE = N"A/  "
               DISPLAY "NATIONAL-EDITED FILLED"
           ELSE
               DISPLAY "NATIONAL-EDITED NOT FILLED"
           END-IF.
           MOVE N"45" TO I.
           IF I IS NUMERIC AND I = 45
               DISPLAY "FORTY-FIVE"
           ELSE
               DISPLAY "NOT FORTY-FIVE"
           END-IF.
           MOVE N"12345" TO I.
           IF I IS NUMERIC AND I = 345
               DISPLAY "THREE LOW DIGITS"
           ELSE
               DISPLAY "NOT THE LOW DIGITS"
           END-IF.
           STOP RUN.
