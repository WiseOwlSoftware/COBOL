      *>--- conformance-case
      *> id: corresponding-ignores-index-items-85
      *> rules: [1985-GR-VI.6.4.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.3 GR4: "A data item that is subordinate to D1 or D2
      *> and contains a REDEFINES, RENAMES, OCCURS, or USAGE IS INDEX
      *> clause is ignored, as well as those data items subordinate to
      *> the data item that contains the REDEFINES, OCCURS, or USAGE IS
      *> INDEX clause."
      *> X1 has the clause itself; Y1 is subordinate to GX, which has it.
      *> Both hold occurrence 2 in G1 and occurrence 5 in G2. MOVE
      *> CORRESPONDING moves T only, so the items of G2 still name
      *> occurrence 5 of the table: T, 5, 5. Fails with 2 on the second
      *> line if an index data item takes part, and with 2 on the third
      *> if only an entry's own USAGE clause is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A11CRIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  X1 USAGE IS INDEX.
           05  GX USAGE IS INDEX.
               10  Y1.
           05  T PIC X VALUE "T".
       01  G2.
           05  X1 USAGE IS INDEX.
           05  GX USAGE IS INDEX.
               10  Y1.
           05  T PIC X VALUE "Z".
       01  TB.
           05  E PIC X OCCURS 9 TIMES INDEXED BY I.
       PROCEDURE DIVISION.
       P1.
           MOVE "123456789" TO TB.
           SET I TO 2.
           SET X1 OF G1 TO I.
           SET Y1 OF G1 TO I.
           SET I TO 5.
           SET X1 OF G2 TO I.
           SET Y1 OF G2 TO I.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY T OF G2.
           SET I TO 9.
           SET I TO X1 OF G2.
           DISPLAY E (I).
           SET I TO 9.
           SET I TO Y1 OF G2.
           DISPLAY E (I).
           STOP RUN.
