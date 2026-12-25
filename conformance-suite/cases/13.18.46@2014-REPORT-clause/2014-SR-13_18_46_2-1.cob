      *>--- conformance-case
      *> id: 2014-SR-13_18_46_2-1
      *> rules: [2014-SR-13.18.46.2-1, 2002-SR-13.16.44.2-1,
      *>    SR-13.18.46.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_46_2-1-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.46.2 SR1 (§2002:13.16.44.2 SR1, §2023:13.18.46.3
      *> SR1): "Each report-name-1 shall be the subject of a report
      *> description entry in the report section of the same source
      *> element. The order of appearance of each report-name-1 is not
      *> significant."
      *> The contained program names a report of the program that
      *> contains it. The report-name is global, but its report
      *> description entry is not in the same source element. A
      *> compiler that looks the name up as any global name accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTOUT1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPO ASSIGN TO "rptout1.prt".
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
       PROGRAM-ID. RPTIN1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPI ASSIGN TO "rptin1.prt".
       DATA DIVISION.
       FILE SECTION.
<<     FD  RPI REPORT IS RPT.
       PROCEDURE DIVISION.
       B-PARA.
           EXIT PROGRAM.
       END PROGRAM RPTIN1.
       END PROGRAM RPTOUT1.
