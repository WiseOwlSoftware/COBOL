      *>--- conformance-case
      *> id: suite14_flag_02_close_unit
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR4c: "A CLOSE statement shall be flagged if it
      *> specifies either the WITH NO REWIND phrase or the UNIT phrase."
      *> A CLOSE statement with the UNIT phrase is flagged. The warning
      *> changes no result.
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
           CLOSE F1 UNIT
           DISPLAY "CLOSED"
           STOP RUN.
