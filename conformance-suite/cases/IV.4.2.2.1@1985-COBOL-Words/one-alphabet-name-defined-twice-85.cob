      *>--- conformance-case
      *> id: one-alphabet-name-defined-twice-85
      *> rules: [1985-SR-IV.4.2.2.1.1-p4]
      *> flag: {kind: syntax, at: [85]}
      *> control: one-alphabet-name-defined-twice-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1.1 p4: "all user-defined words within a given
      *> disjoint set must be unique"
      *> Two alphabets have one name, which takes no qualifier. No
      *> statement or clause refers to it: fails if a duplicate is
      *> reported only at an ambiguous reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHTWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ONE-NAME IS NATIVE
<<         ALPHABET ONE-NAME IS STANDARD-1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
