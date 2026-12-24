      *>--- conformance-case
      *> id: suite23_flag_14_acts_on_the_replaced_text_control
      *> rules: [GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR5: "If the FLAG-14 directive is not
      *> specified, the default for all options is off." The control of
      *> suite23_flag_14_acts_on_the_replaced_text: the same program
      *> without the directive. That test fails when the marked line is
      *> flagged here too. Fails if the program is not accepted or
      *> prints another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23STG14C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           REPLACE ==XX1== BY ==VALUE ZERO==.
<<     01 E PIC ZZ9 XX1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
