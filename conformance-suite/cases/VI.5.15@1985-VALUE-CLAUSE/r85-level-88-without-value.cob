      *>--- conformance-case
      *> id: r85-level-88-without-value
      *> rules: [1985-GR-VI.5.15.5-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-level-88-without-value-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.5 GR1: "In a condition-name entry, the VALUE
      *> clause is required. The VALUE clause and the condition-name
      *> itself are the only two clauses permitted in the entry."
      *> The condition-name entry has no VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8588NV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
<<         88  B.
       PROCEDURE DIVISION.
       P1.
           IF B DISPLAY "TRUE" ELSE DISPLAY "FALSE".
           STOP RUN.
