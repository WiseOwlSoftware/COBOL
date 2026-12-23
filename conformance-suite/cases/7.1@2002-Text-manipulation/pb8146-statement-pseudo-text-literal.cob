      *>--- conformance-case
      *> id: pb8146-statement-pseudo-text-literal
      *> rules: [1985-SR-IV.4.2.1-5, SR-8.3.5-5, 2002-SR-7.1-p2,
      *>    2014-SR-7.2-p2]
      *> source-format: fixed
      *>---
      *> A literal in the pseudo-text of a REPLACE statement is a
      *> text-word there. "The closing delimiter shall be immediately
      *> followed by one of the separators space, comma, semicolon,
      *> period, right parenthesis, or closing pseudo-text delimiter."
      *> (§2023:8.3.5 SR5) §1985:IV.4.2.1 SR5 states the same rule, and
      *> COBOL-85 excepts the COPY and REPLACE statements from the
      *> correctness it leaves to the processed text (§1985:XII.3.4
      *> GR9). No text matches the operand, so only the statement can
      *> break the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8146P.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           REPLACE =="A"C== BY =="B"==.
           DISPLAY "OK".
           REPLACE OFF.
           STOP RUN.
