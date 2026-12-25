      *>--- conformance-case
      *> id: directive_after_a_continued_literal
      *> rules: [SR-7.3.3-8, 2014-SR-7.3.2-8, 2002-SR-7.2.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR8 (§2014:7.3.2 SR8, §2002:7.2.2 SR8): a compiler
      *> directive may be specified anywhere except "between the lines
      *> of a continued character-string". The DEFINE directive follows
      *> the last line of the continued literal.
      *> The control of directive-between-the-lines-of-a-literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRCONT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "AB"-
               "CD".
       >>DEFINE X AS 1
           STOP RUN.
