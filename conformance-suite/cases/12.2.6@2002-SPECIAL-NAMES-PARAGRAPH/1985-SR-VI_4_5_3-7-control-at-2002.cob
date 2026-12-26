      *>--- conformance-case
      *> id: 1985-SR-VI_4_5_3-7-control-at-2002
      *> rules: [2002-SR-12.2.6.2-16, 2014-SR-12.3.6.2-16,
      *>    SR-12.3.7.3-16]
      *> accept: {from: 2002}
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
