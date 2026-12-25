      *>--- conformance-case
      *> id: 1985-SR-VI_6_26_3-3
      *> rules: [1985-SR-VI.6.26.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_26_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR3: "The composite of operands must not
      *> contain more than 18 digits." A with 10 integer places and B
      *> with 9 decimal places give 19.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(10) VALUE 0.
       01  B PIC V9(9) VALUE 0.
       01  C PIC V9(8) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SUBTRACT A FROM B.
           DISPLAY "DONE".
           STOP RUN.
