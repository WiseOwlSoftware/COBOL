      *>--- conformance-case
      *> id: replace-produces-a-source-format-directive
      *> rules: [2002-GR-7.1.3.3-9, 2014-GR-7.2.3.3-9, GR-7.2.4.4-9]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the rule restricts
      *>    the source text: the compiler sees the text that its REPLACE
      *>    statement produces"}
      *> control: replace-produces-a-source-format-directive-control
      *> source-format: fixed
      *>---
      *> §2002:7.1.3.3 GR9: "The text produced as a result of processing
      *> a REPLACE statement shall not contain a COPY statement, a
      *> REPLACE statement, a SOURCE FORMAT directive, a comment, or a
      *> blank line." The REPLACE statement and the text it acts on
      *> stand on the marked line. The word Q>SOURCE becomes >>SOURCE,
      *> and the result is a SOURCE FORMAT directive.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLSRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-P.
<<     REPLACE LEADING ==Q== BY ==>==. Q>SOURCE FORMAT FREE
           DISPLAY "END".
           STOP RUN.
