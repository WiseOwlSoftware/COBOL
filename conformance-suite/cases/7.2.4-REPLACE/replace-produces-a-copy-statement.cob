      *>--- conformance-case
      *> id: replace-produces-a-copy-statement
      *> rules: [2002-GR-7.1.3.3-9, 2014-GR-7.2.3.3-9, GR-7.2.4.4-9]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the rule restricts
      *>    the source text: the compiler sees the text that its REPLACE
      *>    statement produces"}
      *> control: replace-produces-a-copy-statement-control
      *> files: [RPLPRD.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.3.3 GR9: "The text produced as a result of processing
      *> a REPLACE statement shall not contain a COPY statement, a
      *> REPLACE statement, a SOURCE FORMAT directive, a comment, or a
      *> blank line." The REPLACE statement and the text it acts on
      *> stand on the marked line. The word QQPY becomes COPY, and the
      *> result is a COPY statement.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLCPY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-P.
<<     REPLACE LEADING ==QQ== BY ==CO==. QQPY RPLPRD.
           DISPLAY "END".
           STOP RUN.
