      *>--- conformance-case
      *> id: turn-file-name-after-the-second-exception-name
      *> rules: [SR-7.3.25.3-4, 2014-SR-7.3.20.2-5, 2002-SR-7.2.19.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: turn_directive_with_a_file_name
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.3 SR4: "If file-name-1 is specified,
      *> exception-name-1 shall begin with the COBOL characters
      *> 'EC-I-O'."
      *> The first exception-name of the marked line does, and the
      *> second does not.
      *> Fails if only the first exception-name is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNFIL2.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>TURN EC-I-O F1 EC-SIZE F2 CHECKING ON
           DISPLAY "DONE"
           STOP RUN.
