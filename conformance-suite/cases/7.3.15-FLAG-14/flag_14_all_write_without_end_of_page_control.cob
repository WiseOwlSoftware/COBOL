      *>--- conformance-case
      *> id: flag_14_all_write_without_end_of_page_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." m: "A
      *> WRITE statement that allows an END-OF-PAGE phrase when the
      *> END-OF-PAGE phrase is not specified shall be flagged."
      *> The statement has the phrase. The directive is the same: the
      *> control of flag_14_all_write_without_end_of_page, which fails
      *> when the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF21C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P3BF21C.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 LINAGE IS 5 LINES.
       01 F1-R PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "LINE1" TO F1-R
       >>FLAG-14 ALL ON
<<         WRITE F1-R AT END-OF-PAGE DISPLAY "PAGE" END-WRITE
           CLOSE F1
           DISPLAY "WRITTEN"
           STOP RUN.
