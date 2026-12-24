      *>--- conformance-case
      *> id: suite14-picture-zero-suppressed-significand
      *> rules: [GR-13.18.40.4-13, 2014-GR-13.18.40.3-12]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the general rule
      *>    states which character-strings are valid"}
      *> control: suite14_picture_floating_exponent_forms
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the rule is a general rule, and of a general rule
      *> that could have been a syntax rule the standard says "An
      *> implementation may, but is not required to, flag violations of
      *> such rules" (§2023:4.2.2, §2014:3.2.1).
      *> §2014:13.18.40.3 GR12: "Neither floating insertion editing nor
      *> zero suppression with replacement shall be specified for the
      *> significand."
      *> The significand has zero suppression. The general rule states
      *> the character-strings that are valid.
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
