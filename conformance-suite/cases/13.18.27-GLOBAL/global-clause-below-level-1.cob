      *>--- conformance-case
      *> id: global-clause-below-level-1
      *> rules: [SR-13.18.27.3-1, 2014-SR-13.18.27.2-1,
      *>    2002-SR-13.16.25.2-1, 1985-SR-X.4.6.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: global_clause_at_level_1
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR1: "The GLOBAL clause may be specified only
      *> in the following entries: a) A constant entry. b) A data
      *> description entry whose level-number is 1 that is specified in
      *> the file, working-storage, local-storage, or linkage section.
      *> c) A screen-description entry whose level-number is 1. d) A
      *> file description entry. e) A report description entry."
      *> The GLOBAL clause is written in an entry of level 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5L001.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05  H PIC X(4) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
