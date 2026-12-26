      *>--- conformance-case
      *> id: picture-s-with-an-editing-symbol-85
      *> rules: [1985-GR-VI.5.9.4-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: picture-s-with-an-editing-symbol-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR6a: the character-string of a numeric edited
      *> item "is restricted to certain combinations of the symbols
      *> 'B', '/', 'P', 'V', 'Z', '0', '9', ',', '.', '*', '+', '-',
      *> 'CR', 'DB', and the currency symbol." The symbol S is not one
      *> of them, and the point of S9.9 makes no other category
      *> possible.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICSED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC S9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -1.5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
