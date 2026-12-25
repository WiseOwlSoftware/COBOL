      *>--- conformance-case
      *> id: paragraph-header-in-area-b-85-control
      *> rules: [1985-SR-IV.7.3.3-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of paragraph-header-in-area-b-85: the paragraph
      *> header begins in area A, in character position 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PHDRBC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
           SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "HEADER".
           STOP RUN.
