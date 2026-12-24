      *>--- conformance-case
      *> id: suite14_flag_02_turn_ec_program_arg_omitted
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4, GR-7.3.14.4-5,
      *>    2014-GR-7.3.11.3-5]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: suite14_flag_02_turn_ec_program_arg_omitted_control
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR4b: "EC-PROGRAM-NOT-FOUND shall be flagged if"
      *> A TURN directive for EC-PROGRAM-ARG-OMITTED in a program that
      *> calls a function is flagged. The warning changes no result.
      *> The marked line is flagged. The control,
      *> suite14_flag_02_turn_ec_program_arg_omitted_control, is the
      *> same program without the directive: its marked line draws no
      *> flag. Fails if the compiler reports no diagnostic at the
      *> marked line that it does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1YMD4PW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON
<<     >>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON
           COMPUTE N = FUNCTION ABS(-3)
           DISPLAY N
           STOP RUN.
