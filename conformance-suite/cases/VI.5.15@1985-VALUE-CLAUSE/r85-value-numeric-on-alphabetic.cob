      *>--- conformance-case
      *> id: r85-value-numeric-on-alphabetic
      *> rules: [1985-GR-VI.5.15.4-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-value-numeric-on-alphabetic-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.4 GR1b: "If the category of the item is
      *> alphabetic, alphanumeric, alphanumeric edited, or numeric
      *> edited, all literals in the VALUE clause must be nonnumeric
      *> literals."
      *> The alphabetic item has a numeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  AL PIC AAA VALUE 123.
       01  XE PIC XBX VALUE "1 2".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "[" AL "][" XE "]".
           STOP RUN.
