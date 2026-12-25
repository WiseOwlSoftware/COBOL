      *>--- conformance-case
      *> id: 1985-SR-VI_4_5_3-7-control
      *> rules: [1985-SR-VI.4.5.3-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR7: "The same symbolic-character-1 must appear
      *> only once in a SYMBOLIC CHARACTERS clause." The program
      *> without the violation; the control of 1985-SR-VI_4_5_3-7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAXC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-A SYM-B ARE 66 67.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
