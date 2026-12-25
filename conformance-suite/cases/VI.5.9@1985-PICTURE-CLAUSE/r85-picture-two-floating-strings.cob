      *>--- conformance-case
      *> id: r85-picture-two-floating-strings
      *> rules: [1985-GR-VI.5.9.5-9]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-two-floating-strings-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.5 GR9: "The symbols '+', '-', '*', 'Z', and the
      *> currency symbol, when used as floating replacement characters,
      *> are mutually exclusive within a given character-string."
      *> The character-string has a floating string of plus signs and
      *> one of currency symbols.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85TWOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC ++$$9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
