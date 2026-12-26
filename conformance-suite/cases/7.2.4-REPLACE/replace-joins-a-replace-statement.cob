      *>--- conformance-case
      *> id: replace-joins-a-replace-statement
      *> rules: [2002-GR-7.1.3.3-9, 2014-GR-7.2.3.3-9, GR-7.2.4.4-9]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the rule restricts
      *>    the source text: the compiler sees the text that its REPLACE
      *>    statement produces"}
      *> control: replace-joins-a-replace-statement-control
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.4 GR9 (§2014:7.2.3.3 GR9, §2002:7.1.3.3 GR9): "The
      *> text produced as a result of processing a REPLACE statement
      *> shall not contain a COPY statement, a REPLACE statement, a
      *> SOURCE FORMAT directive, a comment, or a blank line."
      *> The words (4) are replaced by nothing, so REPL and ACE become one
      *> word and the marked line a REPLACE statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPJOINR.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==(4)== BY ====.
           DISPLAY "START".
<<         REPL(4)ACE OFF.
           DISPLAY "END".
           STOP RUN.
