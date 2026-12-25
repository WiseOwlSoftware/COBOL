      *>--- conformance-case
      *> id: 1985-SR-VI_5_7_3-1-control
      *> rules: [1985-SR-VI.5.7.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.7.3 SR1: "A level-number is required as the first
      *> element in each data description entry." The program without
      *> the violation; the control of 1985-SR-VI_5_7_3-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  V PIC X(4) VALUE "ABCD".
       77  W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
