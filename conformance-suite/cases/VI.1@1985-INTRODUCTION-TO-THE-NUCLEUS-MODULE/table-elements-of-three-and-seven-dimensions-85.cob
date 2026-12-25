      *>--- conformance-case
      *> id: table-elements-of-three-and-seven-dimensions-85
      *> rules: [1985-GR-VI.1.2-p1, 1985-GR-VI.1.2-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.1.2 p1 and p2: level 1 has "a capability for
      *> accessing items in up to three-dimensional fixed length
      *> tables", level 2 one "for accessing items in up to
      *> seven-dimensional tables".
      *> Each table has 2 elements in each dimension, one character
      *> each, all "." at first. A goes to the element whose first
      *> subscript alone is 2, B to the one whose second alone is 2,
      *> and so on. The last subscript varies fastest, so in the table
      *> of three dimensions C, B and A are characters 2, 3 and 5 of 8,
      *> and in the table of seven G, F, E, D, C, B and A are
      *> characters 2, 3, 5, 9, 17, 33 and 65 of 128.
      *> Fails when a compiler drops a subscript, confuses two of them
      *> or gives two dimensions the same stride.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIMELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T3.
           02 B1 OCCURS 2.
              03 B2 OCCURS 2.
                 04 B3 PIC X OCCURS 2.
       01  TSEVEN.
        02 A1 OCCURS 2.
         03 A2 OCCURS 2.
          04 A3 OCCURS 2.
           05 A4 OCCURS 2.
            06 A5 OCCURS 2.
             07 A6 OCCURS 2.
              08 A7 PIC X OCCURS 2.
       PROCEDURE DIVISION.
       P-1.
           MOVE ALL "." TO T3 TSEVEN.
           MOVE "A" TO B3 (2, 1, 1).
           MOVE "B" TO B3 (1, 2, 1).
           MOVE "C" TO B3 (1, 1, 2).
           DISPLAY T3.
           MOVE "A" TO A7 (2, 1, 1, 1, 1, 1, 1).
           MOVE "B" TO A7 (1, 2, 1, 1, 1, 1, 1).
           MOVE "C" TO A7 (1, 1, 2, 1, 1, 1, 1).
           MOVE "D" TO A7 (1, 1, 1, 2, 1, 1, 1).
           MOVE "E" TO A7 (1, 1, 1, 1, 2, 1, 1).
           MOVE "F" TO A7 (1, 1, 1, 1, 1, 2, 1).
           MOVE "G" TO A7 (1, 1, 1, 1, 1, 1, 2).
           DISPLAY TSEVEN.
           STOP RUN.
