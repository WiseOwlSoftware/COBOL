      *>--- conformance-case
      *> id: picture-of-simple-insertion-symbols-only-85
      *> rules: [1985-SR-VI.5.9.6-p2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: picture-of-simple-insertion-symbols-only-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.6: "At least one of the symbols 'A', 'X', 'Z',
      *> '9', or '*' or at least two occurrences of one of the symbols
      *> '+', '-', or 'cs' must be present in a PICTURE
      *> character-string." The string B(3) has none of them.
      *> Fails if the compiler looks for a single sign or currency
      *> symbol only and takes B(3) as an edited item of three spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006PB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC B(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
