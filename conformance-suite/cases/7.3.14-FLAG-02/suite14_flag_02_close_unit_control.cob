      *>--- conformance-case
      *> id: suite14_flag_02_close_unit_control
      *> rules: [GR-7.3.14.4-5, 2014-GR-7.3.11.3-5]
      *> accept: {from: 2014}
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR5: "If the FLAG-02 directive is not
      *> specified, the default for all options is off." The control of
      *> suite14_flag_02_close_unit: the same program without the
      *> directive. That test fails when the marked line is flagged
      *> here too. Fails if the program is not accepted or prints
      *> another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1D38UZ0C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "W1D38UZ0C.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
<<         CLOSE F1 UNIT
           DISPLAY "CLOSED"
           STOP RUN.
