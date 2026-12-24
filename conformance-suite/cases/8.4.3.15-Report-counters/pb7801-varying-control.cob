      *>--- conformance-case
      *> id: pb7801-varying-control
      *> rules: [SR-8.4.3.15.3-1, 2014-SR-8.4.2.15.2-1,
      *>    2002-SR-8.4.2.14.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:8.4.3.15.3 SR1 (the same words at
      *> §2002:8.4.2.14.2 SR1 and §2014:8.4.2.15.2 SR1): "In the report
      *> section, PAGE-COUNTER and LINE-COUNTER may be referenced only
      *> in a SOURCE clause." No rule of the VARYING clause admits one
      *> (§2023:13.18.64.3). kb/Work PB7801.
      *> The control: the counters stand in SOURCE clauses alone, and the
      *> VARYING clause references working storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7801D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB7801D.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 3.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 60 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 OCCURS 2 STEP 3
               VARYING VV FROM W BY ABS (W)
               SOURCE VV.
           02  COLUMN 10 PIC 9(4) SOURCE PAGE-COUNTER.
           02  COLUMN 16 PIC 9(4) SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "REPORT WRITTEN".
           STOP RUN.
