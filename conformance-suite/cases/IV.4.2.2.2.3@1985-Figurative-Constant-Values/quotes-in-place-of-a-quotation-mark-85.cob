      *>--- conformance-case
      *> id: quotes-in-place-of-a-quotation-mark-85
      *> rules: [1985-GR-IV.4.2.2.2.3-5]
      *> flag: {kind: syntax, at: [85], why: "the source text shows
      *>    the word QUOTES in the place of a quotation mark"}
      *> control: quote-in-place-of-a-quotation-mark-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.3 GR5: "The word QUOTE or QUOTES cannot be
      *> used in place of a quotation mark in a source program to bound
      *> a nonnumeric literal." The twin of
      *> quote-in-place-of-a-quotation-mark-85, with the other word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QSBOUND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE QUOTES ABD QUOTES TO X.
           DISPLAY X.
           STOP RUN.
