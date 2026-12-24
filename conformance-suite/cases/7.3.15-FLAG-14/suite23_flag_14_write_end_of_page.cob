      *>--- conformance-case
      *> id: suite23_flag_14_write_end_of_page
      *> rules: [GR-7.3.15.4-4, GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_write_end_of_page_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 m): "WRITE-END-OF-PAGE. A WRITE statement
      *> that allows an END-OF-PAGE phrase when the END-OF-PAGE phrase
      *> is not specified shall be flagged."
      *> A file with a LINAGE clause allows the phrase
      *> (§2023:14.9.51.3); the WRITE statement below has none.
      *> The warning changes no result, so the output shows the program
      *> at work and the warning is judged beside it.
      *> Fails if the text is not flagged, or if a flag changes what
      *> the program does.
      *> The marked line is flagged. The control,
      *> suite23_flag_14_write_end_of_page_control, is the same program
      *> without the directive: its marked line draws no flag. Fails if
      *> the compiler reports no diagnostic at the marked line that it
      *> does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S23F14M.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 LINAGE IS 5 LINES.
       01 F1-R PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "LINE1" TO F1-R
       >>FLAG-14 WRITE-END-OF-PAGE ON
<<         WRITE F1-R
           CLOSE F1
           DISPLAY "WRITTEN"
           STOP RUN.
