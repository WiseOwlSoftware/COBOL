      *>--- conformance-case
      *> id: suite23_flag_02_on_to_the_end_of_the_group_control
      *> rules: [GR-7.3.14.4-3, GR-7.3.14.4-2, 2014-GR-7.3.11.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR3: "If OFF is specified, flagging for the
      *> selected option or options is disabled." The control of
      *> suite23_flag_02_on_to_the_end_of_the_group: the same program
      *> with OFF for the option itself in place of the other option.
      *> That test fails when the marked line is flagged here too.
      *> Fails if the program is not accepted or prints another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F02ONC.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 MOVE-TO-SAME-NAME
           DISPLAY "FIRST"
       >>FLAG-02 MOVE-TO-SAME-NAME OFF
           CALL "S23F02O2C"
           STOP RUN.
       END PROGRAM S23F02ONC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F02O2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC XBX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO A
           DISPLAY "[" A "]"
<<         MOVE A TO A
           DISPLAY "SECOND"
           GOBACK.
       END PROGRAM S23F02O2C.
