      *>--- conformance-case
      *> id: flag_02_all_turn_and_function
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_all_turn_and_function_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) a: "ALL: All of the
      *> options apply." b: a TURN directive for EC-PROGRAM shall be
      *> flagged if "the source element calls any function" or "invokes
      *> any method".
      *> The program calls a function. The control,
      *> flag_02_all_turn_and_function_control, has the same directive,
      *> and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every such line,
      *> or that leaves the option out of ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(5) VALUE "abcde".
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 ALL ON
<<     >>TURN EC-PROGRAM CHECKING ON
           MOVE FUNCTION UPPER-CASE(T) TO T
           DISPLAY T
           STOP RUN.
