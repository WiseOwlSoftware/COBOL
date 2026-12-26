      *>--- conformance-case
      *> id: paragraph-headers-on-lines-of-their-own-85-control
      *> rules: [1985-SR-IV.7.3.3-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> paragraph-header-on-the-first-line-of-a-division-85 and
      *> paragraph-header-on-the-first-line-of-a-section-85: each
      *> paragraph header starts in area A of the line after the first
      *> line of its division or section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HDRLINE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "HEADERS".
           STOP RUN.
