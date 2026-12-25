      *>--- conformance-case
      *> id: c13r-source-variable-length-group-flagged
      *> rules: [2014-SR-13.18.53.2-8, SR-13.18.53.3-8]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13r-source-fixed-length-group-legal
      *> requires: [A.4.5, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.53.3 SR8 "Identifier-1 shall not reference a
      *> variable-length group."
      *> VG contains a dynamic-length elementary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RSVLG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rsrv.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  FG.
           05 FD1 PIC X(2) VALUE "AB".
       01  VG.
           05 VD PIC X DYNAMIC LENGTH.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
<<         03  COLUMN 1 PIC X(2) SOURCE IS VG.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
