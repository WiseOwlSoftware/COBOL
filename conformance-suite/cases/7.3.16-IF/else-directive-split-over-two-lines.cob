      *>--- conformance-case
      *> id: else-directive-split-over-two-lines
      *> rules: [SR-7.3.16.3-3, 2014-SR-7.3.14.2-3,
      *>    2002-SR-7.2.13.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: if_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR3: ">>ELSE shall begin on a new line and
      *> shall be specified entirely on that line."
      *> Here the word ELSE is on the line after the indicator.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>IF V = 1
           DISPLAY "A"
<<     >>
           ELSE
           DISPLAY "B"
       >>END-IF
           STOP RUN.
