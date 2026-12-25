      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_14
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.14, 1985-SR-IV.4.2.2.1.1-p4]
      *> flag: {kind: syntax, at: [85], conflict: "a symbolic-character and
      *>    a data-name are the same word"}
      *> control: 1985-SR-IV_4_2_2_1_1-L2_14-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1.1 p4: "All user-defined words, except
      *> segment-numbers and level-numbers, can belong to one and only
      *> one of these disjoint sets."
      *> ZQ is a symbolic-character and a data-name, which
      *> are in two of the sets. Fails if the names of the one set are
      *> not compared with those of the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS14-SYMBOLIC-DATA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS ZQ IS 66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  ZQ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
