      *>--- conformance-case
      *> id: suite23_flag_14_io_status_07_control
      *> rules: [GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR5: "If the FLAG-14 directive is not
      *> specified, the default for all options is off." The control of
      *> suite23_flag_14_io_status_07: the same program without the
      *> directive. That test fails when the marked line is flagged
      *> here too. Fails if the program is not accepted or prints
      *> another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14FC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S23F14FC.dat"
               FILE STATUS IS W-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(5).
       WORKING-STORAGE SECTION.
       01 W-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
<<         IF W-FS = "07"
               DISPLAY "07"
           ELSE
               DISPLAY "NOT 07"
           END-IF
           CLOSE F1
           STOP RUN.
