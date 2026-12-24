      *>--- conformance-case
      *> id: suite14-replace-the-word-copy
      *> rules: [GR-7.2.2.5-p1, 2014-GR-7.2.1.4-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.1.4 p1: "A text-word is a character-string, other
      *> than a comment or the COBOL word 'COPY'"
      *> COPY is not a text-word, so the pseudo-text between the first
      *> delimiters has none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1M0JO2Z.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==COPY== BY ==DISPLAY==.
           DISPLAY "A".
           STOP RUN.
