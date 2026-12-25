      *>--- conformance-case
      *> id: g85-file-status-in-report-section
      *> rules: [1985-SR-VII.2.5.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: g85-file-status-in-report-section-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.5.3 SR2 - "must not be defined in the File Section,
      *> Report Section, or the Communication Section": FS-BAD is
      *> defined in the Report Section. No program breaks this part
      *> alone: an entry of the Report Section can be referenced only
      *> where it defines a sum counter, which is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTATDB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FSTATDB.DAT"
<<             FILE STATUS IS FS-BAD.
           SELECT F2 ASSIGN TO "FSTATD2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05 R1-A PIC X(2).
           05 FILLER PIC X(2).
       FD  F2 REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  FS-GOOD PIC XX.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 FS-BAD COLUMN 1 PIC XX VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           CLOSE F1.
           DISPLAY "DONE".
           STOP RUN.
