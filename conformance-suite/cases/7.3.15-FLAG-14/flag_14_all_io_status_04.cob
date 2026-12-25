      *>--- conformance-case
      *> id: flag_14_all_io_status_04
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_all_io_status_04_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." e: "A
      *> reference to a data item specified in a FILE STATUS clause
      *> that tests for '04' shall be flagged." The rule f is the same
      *> for '07'.
      *> The item is compared with '04'. The control,
      *> flag_14_all_io_status_04_control, has the same directive, and
      *> its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every such line,
      *> or that leaves the option out of ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P3BF14.dat"
               FILE STATUS IS W-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R.
          05 F1-K PIC X(2).
       WORKING-STORAGE SECTION.
       01 W-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
       >>FLAG-14 ALL ON
<<         IF W-FS = "04"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           CLOSE F1
           STOP RUN.
