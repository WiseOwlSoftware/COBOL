      *>--- conformance-case
      *> id: 1985-SR-VI_5_8_3-14-control
      *> rules: [1985-SR-VI.5.8.3-14]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR14: "Index-name-1 must be a unique word
      *> within the program." The program without the violation; the
      *> control of 1985-SR-VI_5_8_3-14.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IY PIC 9.
       01  TAB.
           05  ELT PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
