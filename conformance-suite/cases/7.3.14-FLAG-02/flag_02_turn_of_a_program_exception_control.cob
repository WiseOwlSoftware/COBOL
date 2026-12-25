      *>--- conformance-case
      *> id: flag_02_turn_of_a_program_exception_control
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 b (§2014:7.3.11.3 GR4 b): "A TURN directive
      *> for EC-ALL, EC-PROGRAM, EC-PROGRAM-ARG-OMITTED. or
      *> EC-PROGRAM-NOT-FOUND shall be flagged if" the source element
      *> calls any function.
      *> The TURN directive is for EC-SIZE. The directive is the same:
      *> the control of flag_02_turn_of_a_program_exception, which
      *> fails when the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F02TSIZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON
<<     >>TURN EC-SIZE CHECKING ON
           COMPUTE N = FUNCTION ABS(-3)
           DISPLAY N
           STOP RUN.
