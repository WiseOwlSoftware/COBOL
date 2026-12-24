      *>--- conformance-case
      *> id: external-names-in-two-cases-2002
      *> rules: [2002-SR-8.3.1.1.1-p7]
      *> flag: {kind: syntax, at: [2002]}
      *> control: external_names_of_basic_letters
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 p7: "The implementor shall specify whether
      *> extended letters may be specified in user-defined words
      *> externalized to the operating environment."
      *> Two EXTERNAL items on the marked line have names that differ
      *> only in the case of an extended letter. Where the implementor
      *> allows no such letter there, each name violates this rule.
      *> Where he allows them, the capital is folded to the small
      *> letter (§2002:8.1.2.1 GR4c), so both entries have one
      *> externalized name, against §2002:13.16.20.2 SR2.
      *> Either is reported at the marked line; only silence is wrong.
      *> Fails if a compiler takes the bytes of the names as they are
      *> and accepts the line without a word.
      *> A character set without the letters makes the words illegal
      *> too (§2002:8.1.2.1 GR4a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTPAIR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 CAFÉ PIC X EXTERNAL. 01 café PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED"
           STOP RUN.
