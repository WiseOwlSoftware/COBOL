      *>--- conformance-case
      *> id: pb5700-copy-pseudo-text-word-323-refused
      *> rules: [2002-SR-7.1.2.2-11]
      *> flag: {kind: syntax, at: [2002]}
      *> control: pb5700-copy-pseudo-text-word-323-refused-control
      *> files: [PB5700A.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR11: "The length of a text-word within
      *> pseudo-text and within library text shall be from 1 through 322
      *> character positions".
      *> Pseudo-text-1 holds ONE text-word of 323 character positions:
      *> the letter N and a literal of 322 with its quotation symbols, a
      *> national literal. The literal is written with 160 pairs of
      *> quotation symbols, each pair one character of its content, so
      *> it has the 160 characters that §2002:8.3.1.2.4.2 allows and no
      *> other rule limits it. COBOL-2014 and 2023 allow 65,535
      *> (§2014:7.2.2.2 SR11, §2023:7.2.3.3 SR9).
      *> Fails if the marked statement is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700B.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY PB5700A REPLACING ==N""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""""""""""""""""""""""""""""""""""-
           """"""""""== BY ==S==.
           STOP RUN.
