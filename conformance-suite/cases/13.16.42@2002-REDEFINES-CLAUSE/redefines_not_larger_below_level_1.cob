      *>--- conformance-case
      *> id: redefines_not_larger_below_level_1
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
      *> The control of 2002-SR-13_16_42_2-9: the same program with the
      *> violation removed (the redefinition is as large as the
      *> redefined item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C046.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  A PIC X(4).
           05  B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
