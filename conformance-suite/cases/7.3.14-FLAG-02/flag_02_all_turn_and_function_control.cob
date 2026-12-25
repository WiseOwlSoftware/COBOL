      *>--- conformance-case
      *> id: flag_02_all_turn_and_function_control
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) a: "ALL: All of the
      *> options apply." b: a TURN directive for EC-PROGRAM shall be
      *> flagged if "the source element calls any function" or "invokes
      *> any method".
      *> The program calls no function and invokes no method. The
      *> directive is the same: the control of
      *> flag_02_all_turn_and_function, which fails when the marked
      *> line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF01C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(5) VALUE "abcde".
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 ALL ON
<<     >>TURN EC-PROGRAM CHECKING ON
           MOVE "ABCDE" TO T
           DISPLAY T
           STOP RUN.
