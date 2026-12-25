      *>--- conformance-case
      *> id: pb1356-replace-produces-comment
      *> rules: [2002-GR-7.1.3.3-9, 2014-GR-7.2.3.3-9, GR-7.2.4.4-9]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the rule restricts
      *>    the source text: the compiler sees the text that its REPLACE
      *>    statement produces"}
      *> control: pb1356-replace-produces-comment-control
      *> source-format: fixed
      *>---
      *> §2002:7.1.3.3 GR9: "The text produced as a result of processing
      *> a REPLACE statement shall not contain a COPY statement, a
      *> REPLACE statement, a SOURCE FORMAT directive, a comment, or a
      *> blank line." The REPLACE statement and the text it acts on
      *> stand on the marked line. The word Q>1 becomes *>1, a comment.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1356RC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-P.
<<     REPLACE LEADING ==Q== BY ==*==. DISPLAY AAA. Q>1.
           DISPLAY "END".
           STOP RUN.
