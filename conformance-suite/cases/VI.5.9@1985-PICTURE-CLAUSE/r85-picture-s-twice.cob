      *>--- conformance-case
      *> id: r85-picture-s-twice
      *> rules: [1985-GR-VI.5.9.4-7]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-s-twice-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR7: "Note that the following symbols may
      *> appear only once in a given PICTURE: 'S', 'V', '.', 'CR', and
      *> 'DB'."
      *> The character-string has S twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85STWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  N PIC SS99.
       01  E PIC 99-.
       PROCEDURE DIVISION.
       P1.
           MOVE -7 TO N.
           MOVE N TO E.
           DISPLAY "[" E "]".
           STOP RUN.
