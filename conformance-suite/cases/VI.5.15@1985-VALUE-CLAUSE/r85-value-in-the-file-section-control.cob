      *>--- conformance-case
      *> id: r85-value-in-the-file-section-control
      *> rules: [1985-GR-VI.5.15.6-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-value-in-the-file-section: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VFILC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p85vfil.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
           88  R-ABCD VALUE "ABCD".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RUN".
           STOP RUN.
