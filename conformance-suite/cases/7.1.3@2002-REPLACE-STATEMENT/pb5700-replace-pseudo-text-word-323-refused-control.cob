      *>--- conformance-case
      *> id: pb5700-replace-pseudo-text-word-323-refused-control
      *> rules: [2002-SR-7.1.3.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of pb5700-replace-pseudo-text-word-323-refused: the
      *> same program without the letter N, so the text-word has 322
      *> characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700EK.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZZ1 PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==ZZ1 """"""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""== BY ==ZZ2==.
           DISPLAY "OK" ZZ1.
           STOP RUN.
