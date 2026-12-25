*>--- conformance-case
*> id: g2023-apply-commit-report-file-control
*> rules: [SR-12.4.6.3.3-2]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.11]
*> source-format: free
*>---
*> The control of g2023-apply-commit-report-file:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S2BK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338S2BK.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
           SELECT RPT ASSIGN TO "PB3338S2BK.rpt".
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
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
