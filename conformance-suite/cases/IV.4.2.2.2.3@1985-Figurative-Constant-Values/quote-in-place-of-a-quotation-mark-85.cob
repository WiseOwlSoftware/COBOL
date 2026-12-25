      *>--- conformance-case
      *> id: quote-in-place-of-a-quotation-mark-85
      *> rules: [1985-GR-IV.4.2.2.2.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the source text shows
      *>    the word QUOTE in the place of a quotation mark"}
      *> control: quote-in-place-of-a-quotation-mark-85-control
      *>---
      *> §1985:IV.4.2.2.2.3 GR5: "The word QUOTE or QUOTES cannot be
      *> used in place of a quotation mark in a source program to bound
      *> a nonnumeric literal. Thus QUOTE ABD QUOTE is incorrect as a
      *> way of stating the nonnumeric literal "ABD"."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QBOUND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE QUOTE ABD QUOTE TO X.
           DISPLAY X.
           STOP RUN.
