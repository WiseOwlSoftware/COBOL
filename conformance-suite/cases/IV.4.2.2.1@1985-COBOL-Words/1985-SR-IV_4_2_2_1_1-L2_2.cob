      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_2
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.2, 1985-SR-IV.4.2.2.1.1-p4]
      *> flag: {kind: syntax, at: [85], conflict: "a data-name and
      *>    a cd-name are the same word"}
      *> control: 1985-SR-IV_4_2_2_1_1-L2_2-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1.1 p4: "All user-defined words, except
      *> segment-numbers and level-numbers, can belong to one and only
      *> one of these disjoint sets."
      *> ZQ is a data-name and a cd-name, which
      *> are in two of the sets. Fails if the names of the one set are
      *> not compared with those of the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS02-CD-DATA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  ZQ PIC X VALUE "Z".
       COMMUNICATION SECTION.
<<     CD  ZQ FOR INPUT
           SYMBOLIC QUEUE IS Q1.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
