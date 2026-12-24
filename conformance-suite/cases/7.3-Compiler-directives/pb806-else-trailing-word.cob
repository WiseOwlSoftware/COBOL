      *>--- conformance-case
      *> id: pb806-else-trailing-word
      *> rules: [SR-7.3.16.3-3, SR-7.3.16.3-4, SR-7.3.3-3, SR-7.3.3-6,
      *>    FMT-7.3.16.2, 2014-SR-7.3.2-4, 2014-SR-7.3.14.2-3,
      *>    2014-SR-7.3.14.2-4, 2002-SR-7.2.13.2-3, 2002-SR-7.2.13.2-4,
      *>    2014-SR-7.3.2-3, 2002-SR-7.2.2-3, 2014-SR-7.3.2-6,
      *>    2002-SR-7.2.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: if_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR3: ">>ELSE shall begin on a new line and shall
      *> be specified entirely on that line." §2023:7.3.3 SR3: a
      *> directive "may be followed only by space characters and an
      *> optional inline comment".
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>IF V = 1
           DISPLAY "A"
<<     >>ELSE JUNK
           DISPLAY "B"
       >>END-IF
           STOP RUN.
