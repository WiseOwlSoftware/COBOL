      *>--- conformance-case
      *> id: replace-by-pseudo-text-word-323-control
      *> rules: [2002-SR-7.1.3.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of replace-by-pseudo-text-word-323: the same program
      *> without the letter N, so the text-word of pseudo-text-2 has 322
      *> character positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLBY3XK.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZZ1 PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==ZZ9== BY
<<                 ==""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""==.
           DISPLAY "OK" ZZ1.
           STOP RUN.
