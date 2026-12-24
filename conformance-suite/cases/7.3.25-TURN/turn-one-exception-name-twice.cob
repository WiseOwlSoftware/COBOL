      *>--- conformance-case
      *> id: turn-one-exception-name-twice
      *> rules: [SR-7.3.25.3-3, 2002-SR-7.2.19.2-3, 2014-SR-7.3.20.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: turn_directives_well_formed
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.3 SR3: "No exception-name-1 and file-name-1
      *> combination shall be specified more than once in a TURN
      *> directive." §2014:7.3.20.2 SR3 and §2002:7.2.19.2 SR3 say it of
      *> the exception-name.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNOK.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>TURN EC-SIZE EC-SIZE CHECKING ON
       >>TURN EC-ALL CHECKING OFF
           DISPLAY "DONE"
           STOP RUN.
