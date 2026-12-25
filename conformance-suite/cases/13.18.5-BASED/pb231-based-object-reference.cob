      *>--- conformance-case
      *> id: pb231-based-object-reference
      *> rules: [SR-13.18.5.3-1, 2014-SR-13.18.5.2-1,
      *>    2002-SR-13.16.5.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb231-based-object-reference-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.5.3 SR1: "The subject of the entry shall not be of
      *> class object." (§2002:13.16.5.2 SR1 and §2014:13.18.5.2 SR1 say
      *> the same.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB231BASO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 O USAGE OBJECT REFERENCE BASED.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
