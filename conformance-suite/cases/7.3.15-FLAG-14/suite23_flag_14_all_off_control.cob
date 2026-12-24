      *>--- conformance-case
      *> id: suite23_flag_14_all_off_control
      *> rules: [GR-7.3.15.4-3, GR-7.3.15.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR3: "If OFF is specified, flagging for the
      *> selected option or options is disabled." The control of
      *> suite23_flag_14_all_off: the same program with OFF for all
      *> options after them. That test fails when the marked line is
      *> flagged here too. Fails if the program is not accepted or
      *> prints another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14AOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 VALUE-ZERO NUM-ED-ZERO-FIGCONST ON
       >>FLAG-14 ALL OFF
<<     01 E PIC ZZ9 VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
