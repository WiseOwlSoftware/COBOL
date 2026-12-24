      *>--- conformance-case
      *> id: suite14_flag_02_close_unit
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4, GR-7.3.14.4-5,
      *>    2014-GR-7.3.11.3-5]
      *> accept: {from: 2014}
      *> requires: [A.3-28]
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: suite14_flag_02_close_unit_control
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR4c: "A CLOSE statement shall be flagged if it
      *> specifies either the WITH NO REWIND phrase or the UNIT phrase."
      *> A CLOSE statement with the UNIT phrase is flagged. The warning
      *> changes no result.
      *> The marked line is flagged. The control,
      *> suite14_flag_02_close_unit_control, is the same program
      *> without the directive: its marked line draws no flag. Fails if
      *> the compiler reports no diagnostic at the marked line that it
      *> does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1D38UZ0.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "W1D38UZ0.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 I-O-STATUS-07 ON
           OPEN OUTPUT F1
<<         CLOSE F1 UNIT
           DISPLAY "CLOSED"
           STOP RUN.
