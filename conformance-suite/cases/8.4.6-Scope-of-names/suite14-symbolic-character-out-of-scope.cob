      *>--- conformance-case
      *> id: suite14-symbolic-character-out-of-scope
      *> rules: [2002-SR-8.4.5-p5, 2014-SR-8.4.5-p5, SR-8.4.6.1-p4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_symbolic_character_scope_control
      *> source-format: fixed
      *>---
      *> §2014:8.4.5 (§2002:8.4.5, §2023:8.4.6.1): a word declared
      *> within a configuration section "may be referenced only by
      *> statements and entries either in that source element that
      *> contains a configuration section or in any source element
      *> contained within that source element". The symbolic-character
      *> ST is declared in the first program, and the marked statement
      *> is in a program the first does not contain.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W7A662AC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1
           SYMBOLIC CHARACTERS ST IS 43 IN ASC.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "IW7A662AC"
           CALL "SW7A662AC"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IW7A662AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ST TO R
           DISPLAY R
           GOBACK.
       END PROGRAM IW7A662AC.
       END PROGRAM W7A662AC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SW7A662AC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AS2 IS STANDARD-1
           SYMBOLIC CHARACTERS S2 IS 44 IN AS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE ST TO R
           DISPLAY R
           GOBACK.
       END PROGRAM SW7A662AC.
