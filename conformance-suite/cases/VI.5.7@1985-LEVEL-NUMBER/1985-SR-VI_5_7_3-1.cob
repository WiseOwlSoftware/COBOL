      *>--- conformance-case
      *> id: 1985-SR-VI_5_7_3-1
      *> rules: [1985-SR-VI.5.7.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_5_7_3-1-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.7.3 SR1: "A level-number is required as the first
      *> element in each data description entry." The entry of W begins
      *> with its data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  V PIC X(4) VALUE "ABCD".
<<         W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
