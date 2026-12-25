      *>--- conformance-case
      *> id: open-reversed-relative-file-control
      *> rules: [1985-SR-VII.4.3.3-1]
      *> accept: [85]
      *> requires: [open-reversed-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> open-reversed-relative-file:
      *> the same program over a sequential file. It marks the same place:
      *> REVERSED is an obsolete element (§1985:VII.4.3.1 p1), and a report
      *> of its use is no flag of the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPREV-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "oprev.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
<<         OPEN INPUT F REVERSED.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
