      *>--- conformance-case
      *> id: r85-picture-z-with-asterisk
      *> rules: [1985-GR-VI.5.9.5-3, 1985-GR-VI.5.9.5-9,
      *>    1985-SR-VI.5.9.6-p1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-z-with-asterisk-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.5 GR3: "Only one type of replacement may be used
      *> with zero suppression in a PICTURE clause."
      *> §1985:VI.5.9.5 GR9: "The symbols '+', '-', '*', 'Z', and the
      *> currency symbol, when used as floating replacement characters,
      *> are mutually exclusive within a given character-string."
      *> The character-string has Z and the asterisk.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ZAST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC ZZ**9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
