      *>--- conformance-case
      *> id: 1985-SR-XII_3_3-6
      *> rules: [1985-SR-XII.3.3-6, 1985-GR-XII.3.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR6 (THE REPLACE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The second and the third pseudo-text-1 are a text word of 322
      *> characters. So is the fourth pseudo-text-2, a nonnumeric
      *> literal of two delimiters and 160 pairs of quotation marks:
      *> its value is 160 quotation marks, which the last line counts.
      *> It fails if a replacing text word is refused or cut.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(200).
       01  N PIC 999 VALUE 0.
       01  N-X REDEFINES N PIC XXX.
       PROCEDURE DIVISION.
           REPLACE ==X== BY =="A"==
               ==ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRS
      -    TUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGH
      -    IJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456
      -    789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUV
      -    WXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJK
      -    LMNOPQRSTUVWXYZ01234567==
               BY =="B"==
             =="""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """"""""""""""""""""""""""==
               BY =="C"==
               ==Y== BY
             =="""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """"""""""""""""""""""""""==.
       P1.
           DISPLAY X.
           DISPLAY ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQ
      -    RSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEF
      -    GHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ01234
      -    56789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRST
      -    UVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHI
      -    JKLMNOPQRSTUVWXYZ01234567.
           DISPLAY """""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""".
           MOVE Y TO W.
           INSPECT W TALLYING N FOR ALL QUOTE.
           DISPLAY N-X.
           STOP RUN.
