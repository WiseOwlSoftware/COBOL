      *>--- conformance-case
      *> id: l1c13-if-directive-mid-line
      *> rules: [SR-7.3.16.3-1, SR-7.3.3-2, 2014-SR-7.3.14.2-1,
      *>    2002-SR-7.2.13.2-1, 2014-SR-7.3.2-2, 2002-SR-7.2.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: if_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR1: ">>IF conditional-expression-1 shall begin
      *> on a new line". §2023:7.3.3 SR2: "A compiler directive shall be
      *> preceded only by zero, one, or more space characters." Here a
      *> statement stands before it.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
<<         DISPLAY "Z" >>IF V = 1
           DISPLAY "A"
       >>ELSE
           DISPLAY "B"
       >>END-IF
           STOP RUN.
