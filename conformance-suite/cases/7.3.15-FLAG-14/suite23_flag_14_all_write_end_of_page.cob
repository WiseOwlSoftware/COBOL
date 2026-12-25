      *>--- conformance-case
      *> id: suite23_flag_14_all_write_end_of_page
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_write_end_of_page_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a): "ALL. All of the options apply."
      *> ALL applies every option, here WRITE-END-OF-PAGE, GR4 m). The
      *> marked line is one that no other option flags.
      *> The warning changes no result.
      *> Fails if ALL leaves the option out. The control,
      *> suite23_flag_14_write_end_of_page_control,
      *> is the same program without the directive: its marked line
      *> draws no flag.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14LM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S23F14LM.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 LINAGE IS 5 LINES.
       01 F1-R PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "LINE1" TO F1-R
       >>FLAG-14 ALL ON
<<         WRITE F1-R
           CLOSE F1
           DISPLAY "WRITTEN"
           STOP RUN.
