      *>--- conformance-case
      *> id: data-division-section-header-without-period-85
      *> rules: [1985-SR-III.2-p275]
      *> flag: {kind: syntax, at: [85], unclosed: "the section header
      *>    FILE SECTION has no period that terminates it"}
      *> control: data-division-section-header-without-period-85-control
      *> source-format: fixed
      *>---
      *> §1985:III.2 p275: "In the Environment and Data Divisions, a
      *> section header is composed of reserved words followed by a
      *> separator period." No period follows FILE SECTION, the
      *> marked line, and the entry of F comes next. A compiler whose
      *> Data Division takes the period of a section header as optional
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSNOPER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fsnoper.dat".
       DATA DIVISION.
<<     FILE SECTION
       FD  F.
       01  F-R PIC X.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "W".
       PROCEDURE DIVISION.
       P1.
           DISPLAY W.
           STOP RUN.
