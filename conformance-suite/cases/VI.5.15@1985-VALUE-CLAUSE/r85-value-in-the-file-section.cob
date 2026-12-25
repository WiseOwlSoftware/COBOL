      *>--- conformance-case
      *> id: r85-value-in-the-file-section
      *> rules: [1985-GR-VI.5.15.6-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-value-in-the-file-section-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.6 GR1a: "In level 1, the VALUE clause cannot be
      *> used in the File Section. In the File Section, the VALUE
      *> clause may be used only in condition-name entries".
      *> A record of the File Section has a VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VFIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p85vfil.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
<<     01  R PIC X(4) VALUE "ABCD".
           88  R-ABCD VALUE "ABCD".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RUN".
           STOP RUN.
