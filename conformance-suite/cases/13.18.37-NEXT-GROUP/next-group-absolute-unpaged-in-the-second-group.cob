      *>--- conformance-case
      *> id: next-group-absolute-unpaged-in-the-second-group
      *> rules: [1985-SR-XIII.3.16.3-3, 2002-SR-13.16.35.2-3,
      *>    2014-SR-13.18.37.2-3, SR-13.18.37.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control:
      *>    next-group-absolute-unpaged-in-the-second-group-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.16.3 SR3: "only a relative NEXT GROUP clause may
      *> be specified in any report group description entry within that
      *> report" (the report has no PAGE clause). The later editions
      *> have the same rule: §2023:13.18.37.3 SR3.
      *> The first report group has a relative NEXT GROUP clause and
      *> complies; the second has an absolute one. Fails if only the
      *> first report group of the report is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE LINE PLUS 1 NEXT GROUP PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       01  D2 TYPE DE LINE PLUS 1
<<         NEXT GROUP 7.
           02  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           GENERATE D2.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
