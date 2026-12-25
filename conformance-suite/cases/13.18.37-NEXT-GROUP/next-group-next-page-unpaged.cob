      *>--- conformance-case
      *> id: next-group-next-page-unpaged
      *> rules: [2002-SR-13.16.35.2-3, 2014-SR-13.18.37.2-3,
      *>    SR-13.18.37.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: next-group-next-page-unpaged-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR3 (§2014:13.18.37.2 SR3, §2002:13.16.35.2
      *> SR3): where the report is not divided into pages, only the
      *> relative form of the NEXT GROUP clause may be specified. The
      *> report has no PAGE clause, and the group has NEXT GROUP NEXT
      *> PAGE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGNPUN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ngnpun.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DET TYPE DE
<<         NEXT GROUP NEXT PAGE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
