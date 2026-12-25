*>--- conformance-case
*> id: g2023-apply-commit-report-file
*> rules: [SR-12.4.6.3.3-2]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-apply-commit-report-file-control
*> requires: [A.3-6, A.4.3, A.4.11]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR2 - "File-name-1 shall not represent a sort-merge file, nor a file used by
*> report writer": RPT is the file of a report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S2B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338S2B.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
           SELECT RPT ASSIGN TO "PB3338S2B.rpt".
       I-O-CONTROL.
           APPLY COMMIT ON RELF RPT. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       FD RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       REPORT SECTION.
       RD R1.
       01 L1 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
