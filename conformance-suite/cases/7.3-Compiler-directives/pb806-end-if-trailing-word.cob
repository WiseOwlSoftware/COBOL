      *>--- conformance-case
      *> id: pb806-end-if-trailing-word
      *> rules: [SR-7.3.16.3-5, SR-7.3.3-3, FMT-7.3.16.2,
      *>    2014-SR-7.3.14.2-5, 2002-SR-7.2.13.2-5, 2014-SR-7.3.2-3,
      *>    2002-SR-7.2.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: if_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR5: ">>END-IF shall begin on a new line and
      *> shall be specified entirely on that line."
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>IF V = 1
           DISPLAY "A"
       >>ELSE
           DISPLAY "B"
<<     >>END-IF JUNK
           STOP RUN.
