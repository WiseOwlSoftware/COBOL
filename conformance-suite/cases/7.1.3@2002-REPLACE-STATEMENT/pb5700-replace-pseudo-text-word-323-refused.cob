      *>--- conformance-case
      *> id: pb5700-replace-pseudo-text-word-323-refused
      *> rules: [2002-SR-7.1.3.2-9]
      *> flag: {kind: syntax, at: [2002]}
      *> control: pb5700-replace-pseudo-text-word-323-refused-control
      *> source-format: fixed
      *>---
      *> §2002:7.1.3.2 SR9: "The length of a text-word within
      *> pseudo-text shall be from 1 through 322 characters".
      *> Pseudo-text-1 holds ZZ1 and a text-word of 323 characters: the
      *> letter N and a literal of 322 with its quotation symbols, a
      *> national literal. The literal is written with 160 pairs of
      *> quotation symbols, each pair one character of its content, so
      *> it has the 160 characters that §2002:8.3.1.2.4.2 allows and no
      *> other rule limits it.
      *> Fails if the marked statement is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700E.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZZ1 PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE ==ZZ1 N""""""""""""""""""""""""""""""""""-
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
