      *>--- conformance-case
      *> id: r85-picture-repetition-factor-zero
      *> rules: [1985-GR-VI.5.9.4-7]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-repetition-factor-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR7: "An unsigned nonzero integer which is
      *> enclosed in parentheses following the symbols" is the number of
      *> their consecutive occurrences. The marked line has the integer
      *> zero. A compiler that takes it for no character, or for one,
      *> accepts the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85RPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC X(0).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO W.
           DISPLAY "[" W "]".
           STOP RUN.
