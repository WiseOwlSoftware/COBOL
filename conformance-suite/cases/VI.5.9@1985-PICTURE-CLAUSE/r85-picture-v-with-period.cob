      *>--- conformance-case
      *> id: r85-picture-v-with-period
      *> rules: [1985-GR-VI.5.9.5-5]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-v-with-period-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.5 GR5: "The use of the assumed decimal point,
      *> represented by the symbol 'V' and the actual decimal point,
      *> represented by the insertion character, in the same PICTURE
      *> character-string is disallowed."
      *> The character-string has a V and a period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC 9V9.9.
       PROCEDURE DIVISION.
       P1.
           MOVE 1.2 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
