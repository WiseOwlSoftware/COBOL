      *>--- conformance-case
      *> id: 1985-SR-VI_4_5_3-11-control
      *> rules: [1985-SR-VI.4.5.3-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR11: "b. If nonnumeric and associated with a
      *> THROUGH phrase, must each be one character in length." The
      *> program without the violation; the control of
      *> 1985-SR-VI_4_5_3-11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WALC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS CLS-1 IS "B" THROUGH "C".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
