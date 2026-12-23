      *>--- conformance-case
      *> id: pb7946_special_character_word_broken
      *> rules: [SR-6.3.5-1, 1985-SR-IV.7.2.2-p1,
      *>    2002-SR-6.2.4-p2, 2014-SR-6.3.4-p2]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB7946 - 6.3.4 of COBOL-2014 and 6.2.4 of COBOL-2002:
      *> "A COBOL word, literal, or picture character-string may be
      *> broken such that part of it appears on one or more subsequent
      *> lines"; COBOL-85 IV.7.2.2 has the same permission. 6.3.5 of
      *> COBOL-2023 has no such sentence: it indicates the continuation
      *> of an alphanumeric, a boolean and a national literal, and of
      *> nothing else.
      *> The special-character words ** and >= are COBOL words, so
      *> breaking one is the archaic feature "Continuation of COBOL
      *> words" of COBOL-2002 G.1 item 1 and of COBOL-2014 F.1 item 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7946W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = 3 *
      -    * 2.
           IF N = 9 DISPLAY "power".
           IF N >
      -    = 9 DISPLAY "relation".
           STOP RUN.
