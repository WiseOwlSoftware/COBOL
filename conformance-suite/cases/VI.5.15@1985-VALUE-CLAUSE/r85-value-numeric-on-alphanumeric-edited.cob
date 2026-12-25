      *>--- conformance-case
      *> id: r85-value-numeric-on-alphanumeric-edited
      *> rules: [1985-GR-VI.5.15.4-1, 2002-SR-13.16.61.2-4,
      *>    2014-SR-13.18.63.2-4, SR-13.18.63.3-4]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the source text shows it"}
      *> control: r85-value-numeric-on-alphabetic-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.4 GR1b: "If the category of the item is
      *> alphabetic, alphanumeric, alphanumeric edited, or numeric
      *> edited, all literals in the VALUE clause must be nonnumeric
      *> literals."
      *> The later editions keep the rule for an alphanumeric-edited item
      *> (§2002:13.16.61.2 SR4, §2014:13.18.63.2 SR4, §2023:13.18.63.3
      *> SR4).
      *> The alphanumeric edited item has a numeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VNX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AL PIC AAA VALUE "ABC".
<<     01  XE PIC XBX VALUE 123.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "[" AL "][" XE "]".
           STOP RUN.
