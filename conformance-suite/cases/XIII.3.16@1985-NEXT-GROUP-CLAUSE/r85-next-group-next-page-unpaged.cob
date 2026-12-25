      *>--- conformance-case
      *> id: r85-next-group-next-page-unpaged
      *> rules: [1985-SR-XIII.3.16.3-3, 2002-SR-13.16.35.2-3,
      *>    2014-SR-13.18.37.2-3, SR-13.18.37.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-next-group-absolute-unpaged-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.16.3 SR3: "If the PAGE clause is omitted from the
      *> report description entry only a relative NEXT GROUP clause may
      *> be specified in any report group description entry within that
      *> report." (The later editions have the same rule:
      *> §2023:13.18.37.3 SR3.) The report has no PAGE clause and the
      *> clause is NEXT GROUP NEXT PAGE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1
<<         NEXT GROUP NEXT PAGE.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
