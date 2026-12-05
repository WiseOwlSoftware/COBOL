      *>--- conformance-case
      *> id: pb6714-hyphen-ended-computer-name-85
      *> rules: [1985-SR-VI.4.4.3-1, 1985-SR-IV.4.2.2.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6714 - §1985:IV.4.2.2.1: "the hyphen may not appear as the first or last character in such words".
      *> The lexer cuts A- into A and a hyphen; the refusal is the word's (COBOL2773), once, and the parse's
      *> death at the period after the cut hyphen is its consequence, never a second report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6714HY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. A-.
       PROCEDURE DIVISION.
       P0.
           STOP RUN.
