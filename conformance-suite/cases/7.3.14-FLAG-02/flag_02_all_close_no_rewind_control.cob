      *>--- conformance-case
      *> id: flag_02_all_close_no_rewind_control
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> requires: [A.3-30]
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) a: "ALL: All of the
      *> options apply." c: "A CLOSE statement shall be flagged if it
      *> specifies either the WITH NO REWIND phrase or the UNIT
      *> phrase."
      *> The statement has neither phrase. The directive is the same:
      *> the control of flag_02_all_close_no_rewind, which fails when
      *> the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF02C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P3BF02C.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
       >>FLAG-02 ALL ON
<<         CLOSE F1
           DISPLAY "CLOSED"
           STOP RUN.
