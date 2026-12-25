      *>--- conformance-case
      *> id: r85-picture-repetition-factor-signed
      *> rules: [1985-GR-VI.5.9.4-7]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-repetition-factor-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR7: "An unsigned nonzero integer which is
      *> enclosed in parentheses following the symbols" is the number of
      *> their consecutive occurrences. The marked line has a signed
      *> integer. A compiler that reads any integer there takes it for
      *> X(3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85RPFS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC X(+3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO W.
           DISPLAY "[" W "]".
           STOP RUN.
