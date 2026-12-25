      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-11-4
      *> rules: [2014-SR-13.18.40.2-11, SR-13.18.40.3-14]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_18_40_2-11-legal
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR11 (§2023:13.18.40.3 SR14): "the number of
      *> digit positions described by character-string-1 shall range
      *> from 1 through 31." Each symbol P is one: 20 and 12 are 32.
      *> Fails if only the digits that are stored are counted. The
      *> control has 20 and 11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3521.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC 9(20)P(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
