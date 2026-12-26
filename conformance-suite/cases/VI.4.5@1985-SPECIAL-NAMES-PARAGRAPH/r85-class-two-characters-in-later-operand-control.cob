      *>--- conformance-case
      *> id: r85-class-two-characters-in-later-operand-control
      *> rules: [1985-SR-VI.4.5.3-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-class-two-characters-in-later-operand: the
      *> literal after THROUGH has one character. X, B and A belong to
      *> the class, and E does not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CL2C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS CLS-1 IS "X" "A" THROUGH "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "XBA".
       01  V PIC X(3) VALUE "XBE".
       PROCEDURE DIVISION.
       MAIN-P.
           IF W IS CLS-1 DISPLAY "W IN" ELSE DISPLAY "W OUT".
           IF V IS CLS-1 DISPLAY "V IN" ELSE DISPLAY "V OUT".
           STOP RUN.
