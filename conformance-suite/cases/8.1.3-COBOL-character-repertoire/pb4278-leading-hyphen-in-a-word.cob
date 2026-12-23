      *>--- conformance-case
      *> id: pb4278-leading-hyphen-in-a-word
      *> rules: [GR-8.1.3.2-4, SR-B.3-3, SR-B.3-p255, 2014-GR-B.3.2-p1,
      *>    2014-SR-8.3.1.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB4278 - ISO 8.3.2.1: "The hyphen or underscore
      *> shall not appear as the first or last character in such
      *> words." -NAME is one character-string (ISO 8.3.1), and no
      *> arithmetic expression holds it (a DISPLAY operand is no
      *> expression), so it is a COBOL word that breaks the rule. The
      *> refusal names the rule and the word at every edition
      *> (COBOL2773), where it used to name only the parse error the
      *> minus split caused (COBOL5506).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4278L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NAME PIC X(5) VALUE "CREME".
       PROCEDURE DIVISION.
           DISPLAY -NAME.
           STOP RUN.
