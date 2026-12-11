      *>--- conformance-case
      *> id: pb5658_report_odo_subscripted_refused
      *> rules: [2002-SR-13.16.36.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - COBOL-2014 and COBOL-2023 refuse a subscript
      *> on OCCURS DEPENDING ON data-name-1, the report group's
      *> included.
      *>   cite.py: OK  §2014:13.18.38.2 SR2
      *>   cite.py: OK  §2023:13.18.38.3 SR2
      *> COBOL-2002 admits it (pb5658_report_odo_subscripted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "P5658R2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 CNT-T.
          05 CNT PIC 9 OCCURS 2.
       REPORT SECTION.
       RD RPT PAGE LIMIT 20.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "*"
                OCCURS 1 TO 5 DEPENDING ON CNT (2) STEP 2.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPF INITIATE RPT GENERATE DL
           TERMINATE RPT CLOSE RPF
           STOP RUN.
