      *>--- conformance-case
      *> id: literal-of-two-sign-characters-control
      *> rules: [1985-SR-IV.4.2.2.2.2-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of literal-of-two-sign-characters: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGN2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -5 TO X.
           DISPLAY "OK".
           STOP RUN.
