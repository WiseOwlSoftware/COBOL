      *>--- conformance-case
      *> id: suite23_flag_14_all_io_status_07
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_io_status_07_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a): "ALL. All of the options apply."
      *> ALL applies every option, here I-O-STATUS-07, GR4 f). The
      *> marked line is one that no other option flags.
      *> The warning changes no result.
      *> Fails if ALL leaves the option out. The control,
      *> suite23_flag_14_io_status_07_control,
      *> is the same program without the directive: its marked line
      *> draws no flag.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14LF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S23F14LF.dat"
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
       >>FLAG-14 ALL ON
<<         IF W-FS = "07"
               DISPLAY "07"
           ELSE
               DISPLAY "NOT 07"
           END-IF
           CLOSE F1
           STOP RUN.
