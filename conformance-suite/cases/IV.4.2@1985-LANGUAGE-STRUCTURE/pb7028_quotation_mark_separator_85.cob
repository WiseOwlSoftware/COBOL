      *>--- conformance-case
      *> id: pb7028_quotation_mark_separator_85
      *> rules: [1985-SR-IV.4.2-p1, 1985-SR-IV.4.2.1-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:IV.4.2 p1 (cite.py: OK): "A separator
      *> may be concatenated with another separator or with a
      *> character-string. A character-string may only be concatenated
      *> with a separator." §1985:IV.4.2.1 SR5 (cite.py: OK): "An
      *> opening quotation mark must be immediately preceded by a
      *> space, left parenthesis, or opening pseudo-text delimiter. A
      *> closing quotation mark, when paired with an opening quotation
      *> mark, must be immediately followed by one of the separators
      *> space, comma, semicolon, period, right parenthesis, or
      *> closing pseudo-text delimiter."
      *> The program writes a nonnumeric literal in each legal
      *> neighbourhood: an opening quotation mark after a space (every
      *> DISPLAY), after a left parenthesis (IF ("A" = X)) and after
      *> an opening pseudo-text delimiter (the REPLACE operand
      *> =="X1"==); a closing quotation mark before a space, a right
      *> parenthesis (IF (X = "A")), a comma, a semicolon, a period
      *> and a closing pseudo-text delimiter. The REPLACE statement
      *> rewrites the literal "X1" of the last DISPLAY into "X2".
      *> Derivation: X holds A, so both conditions are true and show 1
      *> and 2; the semicolon-separated statements show C and D; the
      *> comma-separated operands show E and F, one after the other
      *> with nothing between (DISPLAY "E", "F" shows EF); the REPLACE
      *> has changed the last literal, so it shows X2.
      *> How it can fail: a compiler that takes the quotation mark
      *> next to a parenthesis, comma, semicolon or pseudo-text
      *> delimiter as part of the literal, or does not match the
      *> literal in the pseudo-text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028QMS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       REPLACE =="X1"== BY =="X2"==.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF ("A" = X) DISPLAY "1".
           IF (X = "A") DISPLAY "2".
           DISPLAY "C"; DISPLAY "D".
           DISPLAY "E", "F".
           DISPLAY "X1".
           STOP RUN.
