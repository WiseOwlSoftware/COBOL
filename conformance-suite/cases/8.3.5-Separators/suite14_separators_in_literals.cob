      *>--- conformance-case
      *> id: suite14_separators_in_literals
      *> rules: [2014-SR-8.3.2-p1, SR-8.3.5-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:8.3.2 (§2023:8.3.5): "A separator is one of the
      *> following, except when appearing in a literal". The same
      *> characters inside a nonnumeric literal are its characters at
      *> every edition.
      *> Every literal holds separators: commas and semicolons followed
      *> by a space, a period followed by a space, parentheses that do
      *> not balance, a quotation mark written twice, two equal signs.
      *> The REPLACE statement puts the pseudo-text with the literal in
      *> the place of LIT; the equal signs of the literal do not end
      *> that pseudo-text. All are displayed as written.
       REPLACE ==LIT== BY =="X == Y ==Z== "==.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6B42EEA.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A, B; C. D, ".
           DISPLAY ")(( A ) (".
           DISPLAY "A""B"" ".
           DISPLAY "A  *> B. STOP RUN. ".
           DISPLAY LIT "END".
           STOP RUN.
