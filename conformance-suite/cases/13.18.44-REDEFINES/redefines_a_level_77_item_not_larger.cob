      *>--- conformance-case
      *> id: redefines_a_level_77_item_not_larger
      *> rules: [SR-13.18.44.3-8, 2014-SR-13.18.44.2-8,
      *>    2002-SR-13.16.42.2-9, 1985-SR-VI.5.10.3-6,
      *>    SR-13.18.44.3-2,
      *>    2014-SR-13.18.44.2-2,
      *>    2002-SR-13.16.42.2-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_44_2-8: the level 77 item B that
      *> redefines the level 77 item A is as large as A, and shows its
      *> content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDL77C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 A PIC XX.
       77 B REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "PQ" TO A
           DISPLAY B
           STOP RUN.
