      *>--- conformance-case
      *> id: pb5700-replace-pseudo-text-word-322-accepted
      *> rules: [2002-SR-7.1.3.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:7.1.3.2 SR9: "The length of a text-word within
      *> pseudo-text shall be from 1 through 322 characters".
      *> Pseudo-text-1 holds ZZ1 and ONE text-word of 322 characters, an
      *> alphanumeric literal of 320 characters and its two quotation
      *> symbols. The literal is written with 160 pairs of quotation
      *> symbols, each pair one character of its content, so it has the
      *> 160 characters that §2002:8.3.1.2.1.2 allows and no other rule
      *> limits it. The sequence of ZZ1 and that literal is not in the
      *> text, so nothing is replaced and the program displays OKQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700D.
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
