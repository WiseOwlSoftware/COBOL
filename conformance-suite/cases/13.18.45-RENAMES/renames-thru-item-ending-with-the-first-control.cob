      *>--- conformance-case
      *> id: renames-thru-item-ending-with-the-first-control
      *> rules: [SR-13.18.45.3-11, 2014-SR-13.18.45.2-11,
      *>    2002-SR-13.16.43.2-10, 1985-SR-VI.5.11.3-8]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of renames-thru-item-ending-with-the-first.
      *> §1985:VI.5.11.3 SR8: "The beginning of the area described by
      *> data-name-3 must not be to the left of the beginning of the
      *> area described by data-name-2." G2 redefines G: it begins with
      *> the same character as A and ends to the right of the end of A,
      *> so X1 renames the area from A to the end of G2: ABCD.
      *> Fails if the same beginning is refused, or X1 ends with A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENSAMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G.
             10 A PIC X(2) VALUE "AB".
             10 B PIC X(2) VALUE "CD".
          05 G2 REDEFINES G.
             10 D PIC X(4).
          05 C PIC X(2) VALUE "EF".
       66 X1 RENAMES A THRU G2.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY X1.
           STOP RUN.
