      *>--- conformance-case
      *> id: flag_14_all_write_without_end_of_page
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_all_write_without_end_of_page_control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." m: "A
      *> WRITE statement that allows an END-OF-PAGE phrase when the
      *> END-OF-PAGE phrase is not specified shall be flagged."
      *> The statement has no END-OF-PAGE phrase. The control,
      *> flag_14_all_write_without_end_of_page_control, has the same
      *> directive, and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every such line,
      *> or that leaves the option out of ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF21.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P3BF21.dat".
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
