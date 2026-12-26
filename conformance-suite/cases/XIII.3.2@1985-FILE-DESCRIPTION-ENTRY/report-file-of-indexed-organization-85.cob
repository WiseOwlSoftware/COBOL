      *>--- conformance-case
      *> id: report-file-of-indexed-organization-85
      *> rules: [1985-SR-XIII.3.2.3-3]
      *> flag: {kind: syntax, at: [85], conflict: "the REPORT clause
      *>    makes PRT a report file, and its file control entry makes
      *>    it indexed"}
      *> control: r85-report-file-of-relative-organization-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.2.3 SR3: "File-name-1 may only reference a
      *> sequential file." The file control entry makes the report
      *> file an indexed one. No program breaks this part alone: an
      *> indexed file needs a record key in a record of its own, and a
      *> report file has no record description entry (SR4); that entry
      *> stands on lines of its own, which are not marked. Fails if
      *> only ORGANIZATION RELATIVE is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203RIXF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT PRT ASSIGN TO "m12rix.rpt" ORGANIZATION INDEXED
               RECORD KEY IS PRT-KEY.
       DATA DIVISION.
       FILE SECTION.
<<     FD  PRT REPORT IS RPT.
       01  PRT-REC.
           05  PRT-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
