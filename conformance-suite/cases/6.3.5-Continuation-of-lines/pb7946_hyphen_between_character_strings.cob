      *>--- conformance-case
      *> id: pb7946_hyphen_between_character_strings
      *> rules: [1985-SR-IV.7.2.2-p1, 2002-SR-6.2.4-p2, SR-6.3.5-p1,
      *>    GR-6.5-6, 2002-GR-6.4-7, 2002-SR-6.2.4-p1,
      *>    2014-SR-6.3.4-p1, SR-6.2.3.2-6, 2014-SR-6.2.2.1-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB7946 - 6.3.5: "Any entry, sentence, statement,
      *> clause, phrase, or pseudo-text consisting of more than one
      *> character-string may be continued by starting subsequent COBOL
      *> words, literals, or picture character-strings in the
      *> program-text area of a subsequent line". Each hyphen here
      *> stands where one character-string or separator ends and the
      *> next begins, so nothing is broken: the name E ends before its
      *> subscript, as the picture character-string X(4) broken at the
      *> same place would not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7946B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          02 E PIC 9 OCCURS 3.
       01 X PIC 9 VALUE 7.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO E (1).
           MOVE 2 TO E (2).
           MOVE 3 TO E (3).
           MOVE E
      -    (2) TO N.
           IF N = 2 DISPLAY "subscript".
           COMPUTE N = (
      -    X + E (3)
      -    ) * 2.
           IF N = 20 DISPLAY "expression".
           STOP RUN.
