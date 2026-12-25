      *>--- conformance-case
      *> id: r85-report-file-of-relative-organization
      *> rules: [1985-SR-XIII.3.2.3-3]
      *> flag: {kind: syntax, at: [85], conflict: "the REPORT clause
      *>    makes PRT a report file, and its file control entry makes it
      *>    relative"}
      *> control: r85-report-file-of-relative-organization-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.2.3 SR3: "File-name-1 may only reference a
      *> sequential file." The file control entry makes the report file
      *> a relative one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RHF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT PRT ASSIGN TO "R85RHF.RPT" ORGANIZATION RELATIVE.
       DATA DIVISION.
       FILE SECTION.
<<     FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
