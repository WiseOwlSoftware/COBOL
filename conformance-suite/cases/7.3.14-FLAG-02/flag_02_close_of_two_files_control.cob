      *>--- conformance-case
      *> id: flag_02_close_of_two_files_control
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> requires: [A.3-30]
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) c: "A CLOSE statement
      *> shall be flagged if it specifies either the WITH NO REWIND
      *> phrase or the UNIT phrase." Here neither file of the statement
      *> has it. The directive is the same: the control of
      *> flag_02_close_of_two_files, which fails when the marked line is
      *> flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F2CC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M103F2CC-1.dat".
           SELECT F2 ASSIGN TO "M103F2CC-2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(5).
       FD F2.
       01 F2-R PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
       >>FLAG-02 I-O-STATUS-07 ON
<<         CLOSE F1 F2
           DISPLAY "CLOSED"
           STOP RUN.
