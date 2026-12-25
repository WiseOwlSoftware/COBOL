      *>--- conformance-case
      *> id: copy-replacing-that-joins-a-copy-statement-85-control
      *> rules: [1985-GR-XII.2.4-12]
      *> accept: [85]
      *> files: [R85JOIND.cpy]
      *> source-format: fixed
      *>---
      *> The control of copy-replacing-that-joins-a-copy-statement-85: the
      *> words that the replacement joins make the word DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21CJC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           COPY R85JOIND REPLACING ==(4)== BY ====.
           DISPLAY "END".
           STOP RUN.
