      *>--- conformance-case
      *> id: 1985-GR-VI_5_9_5-3
      *> rules: [1985-GR-VI.5.9.5-3, 1985-GR-VI.5.9.5-9]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: 1985-GR-VI_5_9_5-3-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.5 GR3: "Floating insertion editing and editing by
      *> zero suppression and replacement are mutually exclusive in a
      *> PICTURE clause."
      *> §1985:VI.5.9.5 GR9: "The symbols '+', '-', '*', 'Z', and the
      *> currency symbol, when used as floating replacement characters,
      *> are mutually exclusive within a given character-string."
      *> The character-string has a floating string of currency symbols
      *> and a string of Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC $$$ZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
