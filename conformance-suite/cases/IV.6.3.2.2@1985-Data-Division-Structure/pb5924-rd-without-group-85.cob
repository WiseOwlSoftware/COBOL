      *>--- conformance-case
      *> id: pb5924-rd-without-group-85
      *> rules: [1985-FMT-IV.6.3.2.2.1]
      *> requires: [A.4.11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-rd-without-group-85-control
      *>---
      *> §1985:IV.6.3.2.2.1 prints the REPORT SECTION as
      *> {report-group-description-entry} ... after each
      *> report-description-entry, in braces, and §1985:XIII.3.4: the
      *> section "must begin with a report description entry (RD entry)
      *> and be followed by one or more report group description
      *> entries". None follows the marked entry.
      *> Fails if a report without a report group is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOGRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "nogrp85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       REPORT SECTION.
<<     RD  R-1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "REPORT".
           STOP RUN.
