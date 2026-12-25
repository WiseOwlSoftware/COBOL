      *>--- conformance-case
      *> id: pb4278-trailing-hyphen-in-a-word
      *> rules: [GR-8.1.3.2-4, SR-B.3-3, SR-B.3-p255, 2014-GR-B.3.2-p1,
      *>    2014-SR-8.3.1.1-p1, SR-8.3.2.1-p1, 2002-SR-8.3.1.1-p1,
      *>    1985-SR-IV.4.2.2.1-p1]
      *> flag: {kind: syntax, at: {from: 85}, why: "a word and the places
      *>    of its characters are in the source text"}
      *> control: word_with_an_inner_hyphen
      *> source-format: fixed
      *>---
      *> kb/Work PB4278 - ISO 8.3.2.1: "The hyphen or underscore
      *> shall not appear as the first or last character in such
      *> words." ISO 8.3.1: "A character-string is delimited by
      *> separators", and the hyphen is no separator, so NAME- is one
      *> COBOL word that breaks the rule. The refusal names the rule
      *> and the word at every edition (COBOL2773), where it used to
      *> name only the parse error the minus split caused (COBOL1941).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4278T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 NAME- PIC X(5) VALUE "CREME".
       PROCEDURE DIVISION.
           DISPLAY "CREME".
           STOP RUN.
