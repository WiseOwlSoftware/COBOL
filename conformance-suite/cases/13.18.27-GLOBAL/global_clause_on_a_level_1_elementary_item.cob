      *>--- conformance-case
      *> id: global_clause_on_a_level_1_elementary_item
      *> rules: [SR-13.18.27.3-1, 2014-SR-13.18.27.2-1,
      *>    2002-SR-13.16.25.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR1: "The GLOBAL clause may be specified only
      *> in the following entries: a) A constant entry. b) A data
      *> description entry whose level-number is 1 that is specified in
      *> the file, working-storage, local-storage, or linkage section.
      *> c) A screen-description entry whose level-number is 1. d) A
      *> file description entry. e) A report description entry."
      *> The control of global-clause-at-level-77: the same program
      *> with the violation removed (the entry is of level 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C092.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G PIC X(2) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
