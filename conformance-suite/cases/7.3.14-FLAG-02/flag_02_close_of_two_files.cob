      *>--- conformance-case
      *> id: flag_02_close_of_two_files
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_close_of_two_files_control
      *> requires: [A.3-30]
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) c: "A CLOSE statement
      *> shall be flagged if it specifies either the WITH NO REWIND
      *> phrase or the UNIT phrase." Only the second file of the
      *> statement has the phrase. In the control, neither file of the
      *> statement has it.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that looks at the first file
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M103F2C-1.dat".
           SELECT F2 ASSIGN TO "M103F2C-2.dat".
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
<<         CLOSE F1 F2 WITH NO REWIND
           DISPLAY "CLOSED"
           STOP RUN.
