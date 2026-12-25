      *>--- conformance-case
      *> id: flag_02_turn_of_two_exceptions
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_turn_of_two_exceptions_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) b: "A TURN directive
      *> for EC-ALL, EC-PROGRAM, EC-PROGRAM-ARG-OMITTED. or
      *> EC-PROGRAM-NOT-FOUND shall be flagged if" the source element
      *> calls any function. Only the second exception-name of the
      *> directive is one of the four. In the control, neither
      *> exception-name of the directive is one.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that looks at the first
      *> exception-name alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F2E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON
<<     >>TURN EC-SIZE EC-PROGRAM CHECKING ON
           COMPUTE N = FUNCTION ABS(-3)
           DISPLAY N
           STOP RUN.
