      *>--- conformance-case
      *> id: suite23_flag_02_acts_on_the_replaced_text_control
      *> rules: [GR-7.3.14.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR5: "If the FLAG-02 directive is not
      *> specified, the default for all options is off." The control of
      *> suite23_flag_02_acts_on_the_replaced_text: the same program
      *> without the directive. That test fails when the marked line is
      *> flagged here too. Fails if the program is not accepted or
      *> prints another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23STG02C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC XBX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO A.
           DISPLAY "[" A "]".
           REPLACE ==XX1== BY ==MOVE A TO A==.
<<         XX1
           DISPLAY "END"
           STOP RUN.
