      *>--- conformance-case
      *> id: 2014-SR-13_18_46_2-1-control
      *> rules: [2014-SR-13.18.46.2-1, 2002-SR-13.16.44.2-1,
      *>    SR-13.18.46.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_46_2-1: the contained program has
      *> a report description entry of its own for the report-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTOUT2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPO ASSIGN TO "rptout2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPO GLOBAL REPORT IS RPT.
       REPORT SECTION.
       RD  RPT GLOBAL.
       01  DTO TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "O".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTIN2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPI ASSIGN TO "rptin2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPI REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTI TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "I".
       PROCEDURE DIVISION.
       B-PARA.
           EXIT PROGRAM.
       END PROGRAM RPTIN2.
       END PROGRAM RPTOUT2.
