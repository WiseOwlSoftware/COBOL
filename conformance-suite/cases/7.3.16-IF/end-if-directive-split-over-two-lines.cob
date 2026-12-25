      *>--- conformance-case
      *> id: end-if-directive-split-over-two-lines
      *> rules: [SR-7.3.16.3-5, 2014-SR-7.3.14.2-5,
      *>    2002-SR-7.2.13.2-5]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the IF
      *>    directive, its ELSE, and the END-IF on two lines that does
      *>    not end them"}
      *> control: if_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR5: ">>END-IF shall begin on a new line and
      *> shall be specified entirely on that line."
      *> Here the word END-IF is on the line after the indicator.
      *> A compiler reports the indicator that has no word, or the IF or
      *> the ELSE that has no END-IF.
      *> Fails if the marked lines are accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
<<     >>IF V = 1
           DISPLAY "A"
<<     >>ELSE
           DISPLAY "B"
<<     >>
           END-IF
           STOP RUN.
