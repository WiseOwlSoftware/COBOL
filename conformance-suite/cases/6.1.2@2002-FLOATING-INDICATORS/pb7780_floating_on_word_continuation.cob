      *>--- conformance-case
      *> id: pb7780_floating_on_word_continuation
      *> rules: [2002-SR-6.1.2.1-5, 2014-SR-6.2.2.1-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 6.1.2.1 SR5 (2014 6.2.2.1 SR5): 'A floating literal
      *> continuation indicator shall not be specified on a line that
      *> contains a fixed literal continuation indicator.' The hyphen
      *> of each continuation line below continues a COBOL word or a
      *> picture character-string (6.2.4: 'The continuation of a COBOL
      *> word, picture character-string, or literal other than an
      *> alphanumeric, boolean, or national literal is identified by a
      *> fixed continuation indicator'), so it is no fixed LITERAL
      *> continuation indicator, and the literal written after it may
      *> end in the floating indicator. A compiler that bars the two on
      *> one line whatever the hyphen continues refuses the program; one
      *> that joins a part wrongly prints another text (kb/Work PB7780).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7780W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(
      -    6) VALUE "EF"-
           "GHIJ".
       PROCEDURE DIVISION.
           DIS
      -    PLAY "AB"-
           "CD".
           DISPLAY T.
           STOP RUN.
