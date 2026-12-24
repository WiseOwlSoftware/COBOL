      *>--- conformance-case
      *> id: suite14_flag_02_all_off_control
      *> rules: [GR-7.3.14.4-3, 2014-GR-7.3.11.3-3, GR-7.3.14.4-2,
      *>    2014-GR-7.3.11.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR3: "If OFF is specified, flagging for the
      *> selected option or options is disabled." The control of
      *> suite14_flag_02_all_off: the same program with OFF for the
      *> option. That test fails when the marked line is flagged here
      *> too. Fails if the program is not accepted or prints another
      *> line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14F2AOFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AE PIC XX/XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO AE
           DISPLAY AE
       >>FLAG-02 MOVE-TO-SAME-NAME ON
       >>FLAG-02 ALL OFF
<<         MOVE AE TO AE
           DISPLAY "END"
           STOP RUN.
