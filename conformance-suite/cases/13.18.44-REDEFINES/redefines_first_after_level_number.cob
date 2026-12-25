      *>--- conformance-case
      *> id: redefines_first_after_level_number
      *> rules: [SR-13.18.44.3-1, 2014-SR-13.18.44.2-1,
      *>    2002-SR-13.16.42.2-1, 2014-SR-13.16.2-4, 2002-FMT-13.14.1,
      *>    FMT-13.16.2, SR-13.16.3-4, 2002-SR-13.14.2-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR1: "The REDEFINES clause shall immediately
      *> follow the entry-name clause; if the entry-name clause is not
      *> specified, the REDEFINES clause shall immediately follow the
      *> level-number."
      *> The control of redefines-after-picture-unnamed: the same
      *> program with the violation removed (the REDEFINES clause
      *> stands immediately after the level-number).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C035.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(4).
           05  REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
