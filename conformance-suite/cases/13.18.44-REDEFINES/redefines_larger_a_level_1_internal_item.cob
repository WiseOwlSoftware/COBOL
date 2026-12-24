      *>--- conformance-case
      *> id: redefines_larger_a_level_1_internal_item
      *> rules: [SR-13.18.44.3-8, 2014-SR-13.18.44.2-8,
      *>    2002-SR-13.16.42.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR8: "The storage area required for the
      *> subject of the entry shall not be larger than the storage area
      *> required for the data item referenced by data-name-2, unless
      *> the data item referenced by data-name-2 has been specified
      *> with level number 1 and without the EXTERNAL clause."
      *> The control of pb1280-redefines-external-larger: the same
      *> program with the violation removed (the redefined level-1 item
      *> has no EXTERNAL clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C047.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       01 B REDEFINES A PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
