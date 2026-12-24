      *>--- conformance-case
      *> id: l1c13-if-directive-cce-split
      *> rules: [SR-7.3.16.3-1, 2014-SR-7.3.14.2-1, 2002-SR-7.2.13.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: if_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR1: ">>IF conditional-expression-1 shall begin
      *> on a new line and shall be specified entirely on that line."
      *> Here the expression ends on the next line.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
<<     >>IF V =
           1
           DISPLAY "A"
       >>ELSE
           DISPLAY "B"
       >>END-IF
           STOP RUN.
