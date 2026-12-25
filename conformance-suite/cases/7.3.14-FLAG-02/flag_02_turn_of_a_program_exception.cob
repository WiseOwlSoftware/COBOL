      *>--- conformance-case
      *> id: flag_02_turn_of_a_program_exception
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_turn_of_a_program_exception_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 b (§2014:7.3.11.3 GR4 b): "A TURN directive
      *> for EC-ALL, EC-PROGRAM, EC-PROGRAM-ARG-OMITTED. or
      *> EC-PROGRAM-NOT-FOUND shall be flagged if" the source element
      *> calls any function.
      *> The TURN directive is for EC-PROGRAM. The control,
      *> flag_02_turn_of_a_program_exception_control, has the same
      *> directive, and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every TURN
      *> directive of an element that calls a function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F02TPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON
<<     >>TURN EC-PROGRAM CHECKING ON
           COMPUTE N = FUNCTION ABS(-3)
           DISPLAY N
           STOP RUN.
