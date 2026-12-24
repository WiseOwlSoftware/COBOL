      *>--- conformance-case
      *> id: turn-one-file-name-twice
      *> rules: [SR-7.3.25.3-3, 2014-SR-7.3.20.2-4, 2002-SR-7.2.19.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: turn_directive_with_a_file_name
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.3 SR3: "No exception-name-1 and file-name-1
      *> combination shall be specified more than once in a TURN
      *> directive." §2014:7.3.20.2 SR4 and §2002:7.2.19.2 SR4: "No
      *> file-name shall be specified more than once for one exception
      *> condition."
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNFILE.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>TURN EC-I-O F1 F1 CHECKING ON
           DISPLAY "DONE"
           STOP RUN.
