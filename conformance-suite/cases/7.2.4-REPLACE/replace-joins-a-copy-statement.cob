      *>--- conformance-case
      *> id: replace-joins-a-copy-statement
      *> rules: [2002-GR-7.1.3.3-9, 2014-GR-7.2.3.3-9, GR-7.2.4.4-9]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the rule restricts
      *>    the source text: the compiler sees the text that its REPLACE
      *>    statement produces"}
      *> control: replace-joins-a-copy-statement-control
      *> files: [RPLPRD.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.4 GR9 (§2014:7.2.3.3 GR9, §2002:7.1.3.3 GR9): "The
      *> text produced as a result of processing a REPLACE statement
      *> shall not contain a COPY statement, a REPLACE statement, a
      *> SOURCE FORMAT directive, a comment, or a blank line."
      *> The words (4) are replaced by nothing, so CO and PY become one
      *> word and the marked line a COPY statement. The source text
      *> itself holds no word COPY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPJOINC.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==(4)== BY ====.
           DISPLAY "START".
<<         CO(4)PY RPLPRD.
           DISPLAY "END".
           STOP RUN.
