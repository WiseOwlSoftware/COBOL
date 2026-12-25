      *>--- conformance-case
      *> id: 1985-SR-VI_5_9_3-4
      *> rules: [1985-SR-VI.5.9.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_5_9_3-4-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.3 SR4: "The maximum number of characters allowed
      *> in the character-string is 30." The character-string has 31.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBJF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
