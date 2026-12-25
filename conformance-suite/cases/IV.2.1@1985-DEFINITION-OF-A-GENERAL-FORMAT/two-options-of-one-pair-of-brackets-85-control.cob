      *>--- conformance-case
      *> id: two-options-of-one-pair-of-brackets-85-control
      *> rules: [1985-SR-IV.2.1.4-p1]
      *> accept: [85]
      *> requires: [open-reversed-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of two-options-of-one-pair-of-brackets-85:
      *> REVERSED alone. It marks the same place: REVERSED is an
      *> obsolete element, and a report of its use is no flag of the
      *> violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPREVNK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "oprevnr.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
<<         OPEN INPUT F REVERSED.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
