      *>--- conformance-case
      *> id: pb9231-all-of-an-all-literal-85
      *> rules: [1985-GR-IV.4.2.2.2.3-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the source text shows
      *>    the literal that ALL repeats"}
      *> control: pb9231-all-of-an-all-literal-85-control
      *>---
      *> §1985:IV.4.2.2.2.3 GR6: "The literal must be a nonnumeric
      *> literal. The literal must not be a figurative constant."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9231N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE ALL ALL "A" TO A.
           DISPLAY A.
           STOP RUN.
