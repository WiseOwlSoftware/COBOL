      *>--- conformance-case
      *> id: environment-section-header-without-period-85-control
      *> rules: [1985-SR-III.2-p275]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> environment-section-header-without-period-85.
      *> §1985:III.2 p275: "In the Environment and Data Divisions, a
      *> section header is composed of reserved words followed by a
      *> separator period." The marked header
      *> INPUT-OUTPUT SECTION has its period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOPERC.
       ENVIRONMENT DIVISION.
<<     INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ioperc.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R PIC X.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "W".
       PROCEDURE DIVISION.
       P1.
           DISPLAY W.
           STOP RUN.
