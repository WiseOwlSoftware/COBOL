      *>--- conformance-case
      *> id: r85-value-numeric-on-numeric-edited
      *> rules: [1985-GR-VI.5.15.4-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-value-numeric-on-numeric-edited-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.4 GR1b: "If the category of the item is
      *> alphabetic, alphanumeric, alphanumeric edited, or numeric
      *> edited, all literals in the VALUE clause must be nonnumeric
      *> literals. (...) Therefore, the VALUE for an edited item must
      *> be specified in an edited form."
      *> The numeric edited item has a numeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  E PIC ZZ9 VALUE 12.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "[" E "]".
           STOP RUN.
