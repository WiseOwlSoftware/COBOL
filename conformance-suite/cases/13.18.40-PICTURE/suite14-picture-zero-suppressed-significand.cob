      *>--- conformance-case
      *> id: suite14-picture-zero-suppressed-significand
      *> rules: [GR-13.18.40.4-13, 2014-GR-13.18.40.3-12]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the precedence
      *>    rules forbid it too, and they are syntax rules"}
      *> control: suite14_picture_floating_exponent_forms
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.3 GR12: "Neither floating insertion editing nor
      *> zero suppression with replacement shall be specified for the
      *> significand."
      *> The significand has zero suppression. The precedence table
      *> forbids it too: of the symbols that may stand before E it has
      *> none for zero suppression (§2023:13.18.40.6 Table 10,
      *> §2014:13.18.40.5 Table 11, row E), and "The rules of the
      *> PICTURE clause specified in 13.18.40.6, Precedence rules, are
      *> syntax rules" (§2023:5.3.2; §2014:5.3.1 likewise), so a flag
      *> is owed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W2HACNY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 E1 PIC ZZ9E+99.
       01 Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY Z
           STOP RUN.
