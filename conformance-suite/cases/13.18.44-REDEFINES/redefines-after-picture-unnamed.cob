      *>--- conformance-case
      *> id: redefines-after-picture-unnamed
      *> rules: [SR-13.18.44.3-1, 2014-SR-13.18.44.2-1,
      *>    2002-SR-13.16.42.2-1, 1985-SR-VI.5.10.3-1, 2014-SR-13.16.2-4, 2002-SR-13.14.2-4, SR-13.16.3-4,
      *>    1985-SR-VI.5.3.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: redefines_first_after_level_number
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR1: "The REDEFINES clause shall immediately
      *> follow the entry-name clause; if the entry-name clause is not
      *> specified, the REDEFINES clause shall immediately follow the
      *> level-number."
      *> The entry has no data-name and its PICTURE clause stands
      *> between the level-number and REDEFINES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5R002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(4).
<<         05  PIC X(4) REDEFINES A.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
