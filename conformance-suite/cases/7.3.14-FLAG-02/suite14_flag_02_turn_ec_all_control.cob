      *>--- conformance-case
      *> id: suite14_flag_02_turn_ec_all_control
      *> rules: [GR-7.3.14.4-5, 2014-GR-7.3.11.3-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR5: "If the FLAG-02 directive is not
      *> specified, the default for all options is off." The control of
      *> suite14_flag_02_turn_ec_all: the same program without the
      *> directive. That test fails when the marked line is flagged
      *> here too. Fails if the program is not accepted or prints
      *> another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WQW8AS6C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>TURN EC-ALL CHECKING ON
           COMPUTE N = FUNCTION ABS(-3)
           DISPLAY N
           STOP RUN.
