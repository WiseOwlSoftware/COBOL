      *>--- conformance-case
      *> id: pb5700-copy-pseudo-text-word-323-refused-control
      *> rules: [2002-SR-7.1.2.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> files: [PB5700A.cpy]
      *>---
      *> The control of pb5700-copy-pseudo-text-word-323-refused: the
      *> same program without the letter N, so the text-word has 322
      *> character positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700BK.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5700A REPLACING ==""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""== BY ==S==.
           STOP RUN.
