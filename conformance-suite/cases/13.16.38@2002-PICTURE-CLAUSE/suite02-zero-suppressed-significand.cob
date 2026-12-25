      *>--- conformance-case
      *> id: suite02-zero-suppressed-significand
      *> rules: [2002-GR-13.16.38.3-12]
      *> flag: {kind: syntax, at: [2002], why: "the precedence rules
      *>    forbid it too, and they are syntax rules"}
      *> control: suite02_picture_floating_forms
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR12 b): "Neither floating insertion
      *> editing nor zero suppression with replacement shall be
      *> specified for the significand." The two symbols 'Z' are zero
      *> suppression. The precedence table forbids it too: of the
      *> symbols that may stand before E it has none for zero
      *> suppression (§2002:13.16.38.5 Table 11, row E), and the
      *> precedence rules "are syntax rules" (§2002:5.2.1). Fails
      *> if the program is accepted with no diagnostic at the marked
      *> entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02ZSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  E1 PIC ZZ9E+99.
       01  Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY Z
           STOP RUN.
