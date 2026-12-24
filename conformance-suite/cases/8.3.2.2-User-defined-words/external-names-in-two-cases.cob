      *>--- conformance-case
      *> id: external-names-in-two-cases
      *> rules: [SR-8.3.2.2-p7, 2014-SR-8.3.1.1.1-p7]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: external_names_of_basic_letters
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 p7: "The implementor shall specify whether
      *> extended letters may be specified in user-defined words
      *> externalized to the operating environment."
      *> Two EXTERNAL items on the marked line have names that differ
      *> only in the case of an extended letter. Where the implementor
      *> allows no such letter there, each name violates this rule.
      *> Where he allows them, the capital is folded to the small
      *> letter (§2023:8.1.3.2 GR4b), so both entries have one
      *> externalized name, against §2023:13.18.22.3 SR2.
      *> Either is reported at the marked line; only silence is wrong.
      *> Fails if a compiler takes the bytes of the names as they are
      *> and accepts the line without a word.
      *> The same rules are §2014:8.3.1.1.1 p7, §2014:8.1.2.1 GR4c and
      *> §2014:13.18.22.2 SR2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTPAIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 CAFÉ PIC X EXTERNAL. 01 café PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED"
           STOP RUN.
