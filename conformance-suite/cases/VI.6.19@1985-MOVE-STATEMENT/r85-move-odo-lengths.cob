      *>--- conformance-case
      *> id: r85-move-odo-lengths
      *> rules: [1985-GR-VI.6.19.4-2, 1985-GR-VI.6.19.4-5,
      *>    1985-GR-VI.5.8.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.4 GR2: "The length of the data item referenced by
      *> identifier-1 is evaluated only once, immediately before the
      *> data is moved to the first of the receiving operands", and of a
      *> receiving item "Any length evaluation or subscripting
      *> associated with identifier-2 is evaluated immediately before
      *> the data is moved to the respective data item." The DEPENDING ON phrase of G
      *> gives both lengths; N lies outside G, so it alone decides them.
      *> SENDER: N is 4, so 2BCD is moved, to N (its first character, 2)
      *> and to Y. A length evaluated again for Y is 2 and gives 2B.
      *> RECEIVER: N is 1, then takes 3, so G receives three characters,
      *> 3 and two spaces. A length evaluated before the first move
      *> leaves the B and C of G.
      *> GR5: the areas of a group move are filled without consideration
      *> for the items in them "except as noted in the OCCURS clause":
      *> "only that part of the table area that is specified by the
      *> value of the data item referenced by data-name-1 at the start
      *> of the operation will be used" (§1985:VI.5.8.4 GR3a). SENDER
      *> fails if G is moved with its largest length, 2BCDE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVODOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  G.
           05  E PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01  Y PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO N.
           MOVE "2BCDE" TO G.
           MOVE 4 TO N.
           MOVE G TO N Y.
           DISPLAY "SENDER [" Y "]".
           MOVE 5 TO N.
           MOVE "ABCDE" TO G.
           MOVE 1 TO N.
           MOVE "3" TO N G.
           DISPLAY "RECEIVER [" G "]".
           STOP RUN.
