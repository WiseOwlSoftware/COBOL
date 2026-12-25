      *>--- conformance-case
      *> id: copy-by-pseudo-text-word-323
      *> rules: [2002-SR-7.1.2.2-11]
      *> flag: {kind: syntax, at: [2002]}
      *> control: copy-by-pseudo-text-word-323-control
      *> files: [PB5700A.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR11: "The length of a text-word within
      *> pseudo-text and within library text shall be from 1 through 322
      *> character positions".
      *> Here pseudo-text-2 holds ONE text-word of 323 positions: the
      *> letter N and a literal of 322 with its quotation symbols, a
      *> national literal. The literal is written with 160 pairs of
      *> quotation symbols, each pair one character of its content, so
      *> it has the 160 characters that §2002:8.3.1.2.4.2 allows and no
      *> other rule limits it. Pseudo-text-1 matches nothing.
      *> Fails if the length is measured in pseudo-text-1 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYBY3X.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5700A REPLACING ==ZZ9== BY
<<                                ==N""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""==.
           STOP RUN.
