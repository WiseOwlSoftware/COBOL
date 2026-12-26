      *>--- conformance-case
      *> id: r85-copy-text-words-of-322-characters
      *> rules: [1985-SR-XII.2.3-8, 1985-GR-XII.2.4-6]
      *> accept: [85]
      *> files: [R85W322.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR8: "The implementor must allow a length from 1
      *> through 322 characters for a text word within pseudo-text and
      *> within library text."
      *> The library text and the pseudo-text each hold the text word X
      *> of one character and a text word of 322 letters and digits.
      *> The library text also holds a literal of 322 characters: its
      *> two delimiters and 160 pairs of quotation marks, each pair one
      *> character of the value. The two words are replaced by
      *> literals. The word Y is replaced by a literal of 322
      *> characters of the same form, so pseudo-text-2 holds a long text
      *> word too. The program shows A, 160 quotation marks, B and 160
      *> quotation marks again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85W32A.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY R85W322 REPLACING ==X== BY =="A"==
             ==ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTU
      -    VWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJ
      -    KLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ012345678
      -    9ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWX
      -    YZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLM
      -    NOPQRSTUVWXYZ01234567==
               BY =="B"==
             ==Y==
              BY =="""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """"""""""""""""""""""""""""""==.
           STOP RUN.
