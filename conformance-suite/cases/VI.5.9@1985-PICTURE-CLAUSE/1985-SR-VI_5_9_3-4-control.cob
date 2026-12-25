      *>--- conformance-case
      *> id: 1985-SR-VI_5_9_3-4-control
      *> rules: [1985-SR-VI.5.9.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.3 SR4: "The maximum number of characters allowed
      *> in the character-string is 30." The program without the
      *> violation; the control of 1985-SR-VI_5_9_3-4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBJC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
