      *>--- conformance-case
      *> id: fd-unlock-of-a-report-file
      *> rules: [2002-SR-13.3.4.2-8, 2014-SR-13.4.4.2-8, SR-13.4.5.3-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: fd-unlock-of-a-report-file-ok
      *> requires: [A.4.7, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR9 (§2002:13.3.4.2 SR8): a report file may be
      *> referenced only by USE, CLOSE and OPEN with OUTPUT or EXTEND (and,
      *> in 2023, the WHEN phrase of PERFORM). Fails if UNLOCK is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDRPTU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "fdrptu.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 60.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPF
<<         UNLOCK RPF
           CLOSE RPF
           DISPLAY "OK"
           STOP RUN.
