      *>--- conformance-case
      *> id: r85-picture-v-twice
      *> rules: [1985-GR-VI.5.9.4-7, 1985-GR-VI.5.9.4-8]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-v-twice-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR7: "Note that the following symbols may
      *> appear only once in a given PICTURE: 'S', 'V', '.', 'CR', and
      *> 'DB'."
      *> The character-string has V twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  N PIC 9V9V9.
       01  E PIC 9.99.
       PROCEDURE DIVISION.
       P1.
           MOVE 1.25 TO N.
           MOVE N TO E.
           DISPLAY "[" E "]".
           STOP RUN.
