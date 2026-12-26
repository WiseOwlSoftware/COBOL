      *>--- conformance-case
      *> id: condition-name-that-is-a-paragraph-name-85
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.4]
      *> flag: {kind: syntax, at: [85], conflict: "a condition-name
      *>    and a paragraph-name are the same word"}
      *> control: condition-name-that-is-a-paragraph-name-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1.1: "All user-defined words, except
      *> segment-numbers and level-numbers, can belong to one and only
      *> one of these disjoint sets." ZQ is a condition-name, of the
      *> set 4 (condition-names, data-names, and record-names), and a
      *> paragraph-name, of the set 9. Nothing refers to it. A compiler
      *> that compares the data-names with the other sets and keeps the
      *> condition-names apart accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNPARA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F PIC 9 VALUE 1.
<<         88  ZQ VALUE 1.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
<<     ZQ.
           DISPLAY "NO".
