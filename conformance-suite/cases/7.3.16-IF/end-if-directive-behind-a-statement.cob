      *>--- conformance-case
      *> id: end-if-directive-behind-a-statement
      *> rules: [SR-7.3.16.3-5, 2014-SR-7.3.14.2-5,
      *>    2002-SR-7.2.13.2-5]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the IF
      *>    directive, its ELSE, and the END-IF that does not end them"}
      *> control: if_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR5: ">>END-IF shall begin on a new line and
      *> shall be specified entirely on that line."
      *> Here a statement stands before it on its line.
      *> A compiler reports that END-IF, or it takes it for no directive
      *> and reports the IF or the ELSE that has no END-IF.
      *> Fails if the marked lines are accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
<<     >>IF V = 1
           DISPLAY "A"
<<     >>ELSE
<<         DISPLAY "B" >>END-IF
           STOP RUN.
