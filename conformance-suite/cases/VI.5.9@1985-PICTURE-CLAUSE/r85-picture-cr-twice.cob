      *>--- conformance-case
      *> id: r85-picture-cr-twice
      *> rules: [1985-GR-VI.5.9.4-7]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-cr-twice-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR7: "Note that the following symbols may
      *> appear only once in a given PICTURE: 'S', 'V', '.', 'CR', and
      *> 'DB'."
      *> The character-string has CR twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85CRTW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC 99CRCR.
       PROCEDURE DIVISION.
       P1.
           MOVE -7 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
