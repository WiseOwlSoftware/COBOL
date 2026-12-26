      *>--- conformance-case
      *> id: redefines_item_larger_than_its_object_85
      *> rules: [1985-GR-VI.5.10.4-1, GR-13.18.44.4-1,
      *>    1985-SR-VI.5.10.3-6, 2002-GR-13.16.42.3-1,
      *>    2014-GR-13.18.44.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.5.10.4 GR1: "Storage allocation starts at
      *> data-name-2 and continues over a storage area sufficient
      *> to contain the number of character positions in the data
      *> item referenced by the data-name-1 or FILLER clause."
      *> B has six characters and A, which it redefines, three;
      *> both are at level 01, where the sizes may differ. All six
      *> characters of B are kept, and A is its first three. A
      *> compiler that gives B the storage of A alone loses DEF or
      *> writes it over C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFL85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3).
       01  B REDEFINES A PIC X(6).
       01  C PIC X(6) VALUE "UVWXYZ".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDEF" TO B.
           DISPLAY A " " B " " C.
           MOVE "XYZ" TO A.
           DISPLAY A " " B " " C.
           STOP RUN.
