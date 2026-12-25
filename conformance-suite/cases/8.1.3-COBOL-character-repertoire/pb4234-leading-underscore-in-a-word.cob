*>--- conformance-case
*> id: pb4234-leading-underscore-in-a-word
*> rules: [GR-8.1.3.2-4, SR-B.3-3, SR-B.3-p255, 2014-GR-B.3.2-p1,
*>    2014-SR-8.3.1.1-p1, SR-8.3.2.1-p1, 2002-SR-8.3.1.1-p1]
*> flag: {kind: syntax, at: {from: 2002}, why: "a word and the places of its characters are in the source text"}
*> control: word_with_an_inner_hyphen_and_underscore
*> source-format: free
*>---
      *> kb/Work PB4234 - ISO 8.3.2.1: "The hyphen or underscore shall not appear as the first or last character in
      *> such words." _NAME is a COBOL word that breaks that rule, so the refusal names the rule and the word at every
      *> edition (COBOL-85 also lacks the underscore itself), instead of "unexpected '_'" beside a word it split.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4234L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 _NAME PIC X(8).  *> <<
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED".
           STOP RUN.
