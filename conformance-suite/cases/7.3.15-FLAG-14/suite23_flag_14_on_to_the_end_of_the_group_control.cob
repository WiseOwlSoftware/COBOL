      *>--- conformance-case
      *> id: suite23_flag_14_on_to_the_end_of_the_group_control
      *> rules: [GR-7.3.15.4-3, GR-7.3.15.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR3: "If OFF is specified, flagging for the
      *> selected option or options is disabled." The control of
      *> suite23_flag_14_on_to_the_end_of_the_group: the same program
      *> with OFF for the option itself in place of the other option.
      *> That test fails when the marked line is flagged here too.
      *> Fails if the program is not accepted or prints another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14ONC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 VALUE-ZERO
       01 W-A PIC X(5) VALUE "FIRST".
       >>FLAG-14 VALUE-ZERO OFF
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-A
           CALL "S23F14O2C"
           STOP RUN.
       END PROGRAM S23F14ONC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14O2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 E PIC ZZ9 VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           GOBACK.
       END PROGRAM S23F14O2C.
