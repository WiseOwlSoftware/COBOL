      *>--- conformance-case
      *> id: global-clause-at-level-77
      *> rules: [SR-13.18.27.3-1, 2014-SR-13.18.27.2-1,
      *>    2002-SR-13.16.25.2-1, 1985-SR-X.4.6.3-1, 2014-SR-13.16.2-6, SR-13.16.3-6, 2002-SR-13.14.2-6, 1985-SR-X.4.3.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: global_clause_on_a_level_1_elementary_item
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR1: "The GLOBAL clause may be specified only
      *> in the following entries: a) A constant entry. b) A data
      *> description entry whose level-number is 1 that is specified in
      *> the file, working-storage, local-storage, or linkage section.
      *> c) A screen-description entry whose level-number is 1. d) A
      *> file description entry. e) A report description entry."
      *> The GLOBAL clause is written in an entry of level 77.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5L002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     77  G PIC X(2) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
