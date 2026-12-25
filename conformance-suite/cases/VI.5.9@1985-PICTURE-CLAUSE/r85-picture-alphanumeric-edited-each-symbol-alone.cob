      *>--- conformance-case
      *> id: r85-picture-alphanumeric-edited-each-symbol-alone
      *> rules: [1985-GR-VI.5.9.4-5, 1985-GR-VI.5.9.4-2,
      *>    1985-GR-VI.5.9.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR5a: the character-string of an alphanumeric
      *> edited item "must contain at least one 'A' or 'X' and must
      *> contain at least one 'B' or '0' (zero) or '/' (slant)". E1 has
      *> A and no X, and B alone; E2 has 0 alone and E3 / alone. A1 is
      *> alphabetic (GR2a: "Its PICTURE character-string can contain
      *> only the symbol 'A'") and X1 alphanumeric (GR4). M1 is AA9, a
      *> combination of the symbols of GR4 with no X: alphanumeric, and
      *> not alphabetic. INITIALIZE with REPLACING writes the items of
      *> the named category only, so each line shows the category of the
      *> six: ALPHABETIC writes A1, ALPHANUMERIC X1 and M1,
      *> ALPHANUMERIC-EDITED E1, E2 and E3, where the character inserted
      *> stays at its place. Fails if AAB or AA9 is alphabetic, or if 0
      *> or / alone does not make an item edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ANED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  E1 PIC AAB.
           05  E2 PIC X0X.
           05  E3 PIC X/X.
           05  A1 PIC AAA.
           05  X1 PIC XXX.
           05  M1 PIC AA9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "PQ" TO E1 E2 E3.
           MOVE "PQR" TO A1 X1.
           MOVE "PQ7" TO M1.
           INITIALIZE G REPLACING ALPHABETIC DATA BY "ZZZ".
           DISPLAY "[" E1 "][" E2 "][" E3 "][" A1 "][" X1 "][" M1 "]".
           INITIALIZE G REPLACING ALPHANUMERIC DATA BY "111".
           DISPLAY "[" E1 "][" E2 "][" E3 "][" A1 "][" X1 "][" M1 "]".
           INITIALIZE G REPLACING
               ALPHANUMERIC-EDITED DATA BY "KL".
           DISPLAY "[" E1 "][" E2 "][" E3 "][" A1 "][" X1 "][" M1 "]".
           STOP RUN.
