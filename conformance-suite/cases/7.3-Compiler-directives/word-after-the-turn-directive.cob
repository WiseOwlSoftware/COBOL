      *>--- conformance-case
      *> id: word-after-the-turn-directive
      *> rules: [SR-7.3.3-3, SR-7.3.3-6, 2014-SR-7.3.2-3,
      *>    2002-SR-7.2.2-3, 2014-SR-7.3.2-6, 2002-SR-7.2.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: turn_directives_well_formed
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR3: a directive in fixed form "may be followed
      *> only by space characters and an optional inline comment". SR6:
      *> it is composed of the words "specified in the syntax of each
      *> directive".
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNOK.
       PROCEDURE DIVISION.
       MAIN-P.
       >>TURN EC-SIZE EC-BOUND CHECKING ON
<<     >>TURN EC-ALL CHECKING OFF JUNK
           DISPLAY "DONE"
           STOP RUN.
