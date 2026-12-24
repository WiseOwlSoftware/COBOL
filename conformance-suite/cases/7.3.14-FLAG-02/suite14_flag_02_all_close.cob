      *>--- conformance-case
      *> id: suite14_flag_02_all_close
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> requires: [A.3-30]
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: 2014-GR-7_3_11_3-1-io-status-07_control
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR4a: "ALL: All of the options apply."
      *> ALL applies every option, here I-O-STATUS-07. The warning
      *> changes no result.
      *> The marked line is flagged. The control,
      *> 2014-GR-7_3_11_3-1-io-status-07_control, is the same program
      *> but for its names and the directive, which it does not have:
      *> its marked line draws no flag. Fails if the compiler reports
      *> no diagnostic at the marked line that it does not report for
      *> the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1NJXSE8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "W1NJXSE8.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 ALL ON
           OPEN OUTPUT F1
<<         CLOSE F1 WITH NO REWIND
           DISPLAY "CLOSED"
           STOP RUN.
