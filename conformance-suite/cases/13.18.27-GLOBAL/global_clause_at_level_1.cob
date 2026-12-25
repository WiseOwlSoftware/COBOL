      *>--- conformance-case
      *> id: global_clause_at_level_1
      *> rules: [SR-13.18.27.3-1, 2014-SR-13.18.27.2-1,
      *>    2002-SR-13.16.25.2-1, FMT-13.16.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR1: "The GLOBAL clause may be specified only
      *> in the following entries: a) A constant entry. b) A data
      *> description entry whose level-number is 1 that is specified in
      *> the file, working-storage, local-storage, or linkage section.
      *> c) A screen-description entry whose level-number is 1. d) A
      *> file description entry. e) A report description entry."
      *> The control of global-clause-below-level-1: the same program
      *> with the violation removed (the clause stands in the level-1
      *> entry).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C091.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G IS GLOBAL.
           05  H PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
