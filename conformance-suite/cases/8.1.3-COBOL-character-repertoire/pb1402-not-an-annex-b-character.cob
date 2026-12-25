*>--- conformance-case
*> id: pb1402-not-an-annex-b-character
*> rules: [GR-8.1.3.2-4, SR-B.3-1, SR-8.1.3.1-p1, GR-8.1.3.1-p2,
*>    2014-GR-8.1.2.1-4, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1,
*>    2002-SR-C-p1, 2014-SR-B.1-p1, SR-B.1-p1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the word and its characters are in the source text"}
*> control: word_of_basic_letters
*> requires: [A.4.6]
*> source-format: free
*>---
      *> ISO 8.3.2.1 / Annex B (kb/Work PB1402): U+20AC EURO SIGN is no character of Annex B, so it cannot
      *> stand in a COBOL word; the lexer keeps it in the word and the Annex B screen names it at every
      *> target, COBOL-85 too (kb/Work PB4130: it is no extended letter, so the 2002 gate does not apply).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1402N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PREIS€ PIC X(8).  *> <<
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED".
           STOP RUN.
