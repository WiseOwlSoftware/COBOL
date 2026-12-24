      *>--- conformance-case
      *> id: suite23_flag_14_write_end_of_page_control
      *> rules: [GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR5: "If the FLAG-14 directive is not
      *> specified, the default for all options is off." The control of
      *> suite23_flag_14_write_end_of_page: the same program without
      *> the directive. That test fails when the marked line is flagged
      *> here too. Fails if the program is not accepted or prints
      *> another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14MC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S23F14MC.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 LINAGE IS 5 LINES.
       01 F1-R PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "LINE1" TO F1-R
<<         WRITE F1-R
           CLOSE F1
           DISPLAY "WRITTEN"
           STOP RUN.
