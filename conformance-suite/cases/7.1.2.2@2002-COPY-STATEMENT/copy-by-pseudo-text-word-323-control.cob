      *>--- conformance-case
      *> id: copy-by-pseudo-text-word-323-control
      *> rules: [2002-SR-7.1.2.2-11]
      *> accept: [2002]
      *> files: [PB5700A.cpy]
      *> source-format: fixed
      *>---
      *> The control of copy-by-pseudo-text-word-323: the same program
      *> without the letter N, so the text-word of pseudo-text-2 has 322
      *> character positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYBY3XK.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5700A REPLACING ==ZZ9== BY
<<                                ==""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""==.
           STOP RUN.
