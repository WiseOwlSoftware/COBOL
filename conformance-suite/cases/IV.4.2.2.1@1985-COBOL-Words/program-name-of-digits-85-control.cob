      *>--- conformance-case
      *> id: program-name-of-digits-85-control
      *> rules: [1985-SR-IV.4.2.2.1.1-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of program-name-of-digits-85: the same program
      *> without the violation. The program-name has a letter beside
      *> its digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. 123P.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NAMED".
           STOP RUN.
