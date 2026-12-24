      *>--- conformance-case
      *> id: SR-13_10_3-11
      *> rules: [SR-13.10.3-11]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR11: data-name-1 defined in the report section
      *> shall be an elementary report item. R-NAME is PIC X(5) and
      *> R-NUM PIC ZZ9, so their lengths are 5 and 3.
      *> pb1226-constant-length-report-group has the refusal of a group.
      *> Fails if an elementary report item is refused as data-name-1 or
      *> gives another length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTRPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-A.
       WORKING-STORAGE SECTION.
       01  WS-NAME         PIC X(5) VALUE "ABCDE".
       01  WS-NUM          PIC 9(3) VALUE 1.
       01  E-LEN           PIC Z9.
       REPORT SECTION.
       RD  RPT-A.
       01  RPT-LINE TYPE DETAIL LINE PLUS 1.
           05  R-NAME COLUMN 1 PIC X(5) SOURCE WS-NAME.
           05  R-NUM COLUMN 10 PIC ZZ9 SOURCE WS-NUM.
       01  C-LEN-N CONSTANT AS LENGTH OF R-NAME.
       01  C-LEN-M CONSTANT AS LENGTH OF R-NUM.
       PROCEDURE DIVISION.
           MOVE C-LEN-N TO E-LEN
           DISPLAY E-LEN
           MOVE C-LEN-M TO E-LEN
           DISPLAY E-LEN
           STOP RUN.
