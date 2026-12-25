      *>--- conformance-case
      *> id: replace-by-pseudo-text-word-323
      *> rules: [2002-SR-7.1.3.2-9]
      *> flag: {kind: syntax, at: [2002]}
      *> control: replace-by-pseudo-text-word-323-control
      *> source-format: fixed
      *>---
      *> §2002:7.1.3.2 SR9: "The length of a text-word within
      *> pseudo-text shall be from 1 through 322 characters".
      *> Here pseudo-text-2 holds ONE text-word of 323 positions: the
      *> letter N and a literal of 322 with its quotation symbols, a
      *> national literal. The literal is written with 160 pairs of
      *> quotation symbols, each pair one character of its content, so
      *> it has the 160 characters that §2002:8.3.1.2.4.2 allows and no
      *> other rule limits it. Pseudo-text-1 matches nothing.
      *> Fails if the length is measured in pseudo-text-1 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLBY3X.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZZ1 PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==ZZ9== BY
<<                 ==N""""""""""""""""""""""""""""""""""-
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
