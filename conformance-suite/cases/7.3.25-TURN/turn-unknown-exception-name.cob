      *>--- conformance-case
      *> id: turn-unknown-exception-name
      *> rules: [SR-7.3.25.3-2, 2014-SR-7.3.20.2-2, 2002-SR-7.2.19.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: turn_directives_well_formed
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.3 SR2: "Exception-name-1 shall be one of the
      *> exception names listed in 14.6.13.1, Exception conditions."
      *> EC-NOSUCH is none.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNOK.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>TURN EC-SIZE EC-NOSUCH CHECKING ON
       >>TURN EC-ALL CHECKING OFF
           DISPLAY "DONE"
           STOP RUN.
