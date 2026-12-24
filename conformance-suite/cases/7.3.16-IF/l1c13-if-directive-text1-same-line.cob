      *>--- conformance-case
      *> id: l1c13-if-directive-text1-same-line
      *> rules: [SR-7.3.16.3-2, 2014-SR-7.3.14.2-2, 2002-SR-7.2.13.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: if_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR2: "Text-1 shall begin on a new line." Here it
      *> follows the expression.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
<<     >>IF V = 1 DISPLAY "A"
       >>ELSE
           DISPLAY "B"
       >>END-IF
           STOP RUN.
