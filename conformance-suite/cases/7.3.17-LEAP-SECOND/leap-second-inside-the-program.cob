      *>--- conformance-case
      *> id: leap-second-inside-the-program
      *> rules: [SR-7.3.17.3-1, 2014-SR-7.3.15.2-1, 2002-SR-7.2.14.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: leap_second_and_propagate_before_the_program
      *> source-format: fixed
      *>---
      *> §2023:7.3.17.3 SR1: "The LEAP-SECOND directive shall not be
      *> specified within a compilation unit."
      *> Fails if the marked line is accepted in silence.
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTSIDE.
<<     >>LEAP-SECOND OFF
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
