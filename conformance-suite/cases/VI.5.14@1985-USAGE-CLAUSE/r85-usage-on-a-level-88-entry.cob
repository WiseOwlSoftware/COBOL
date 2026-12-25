      *>--- conformance-case
      *> id: r85-usage-on-a-level-88-entry
      *> rules: [1985-SR-VI.5.14.3-1, 1985-GR-VI.5.15.5-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-usage-on-a-level-88-entry-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.14.3 SR1: "The USAGE clause may be written in any
      *> data description entry with a level-number other than 66 or
      *> 88."
      *> §1985:VI.5.15.5 GR1: "In a condition-name entry, the VALUE
      *> clause is required. The VALUE clause and the condition-name
      *> itself are the only two clauses permitted in the entry."
      *> The level 88 entry has a USAGE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "ABC".
<<         88  C VALUE "ABC" USAGE DISPLAY.
       PROCEDURE DIVISION.
       P1.
           IF C DISPLAY "TRUE" ELSE DISPLAY "FALSE".
           STOP RUN.
