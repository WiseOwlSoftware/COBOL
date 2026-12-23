      *>--- conformance-case
      *> id: pb7726-report-occurs-indexed
      *> rules: [FMT-13.18.38.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The report OCCURS format has no INDEXED BY phrase
      *> (§2002:13.16.36.1, §2014:13.18.38.1, §2023:13.18.38.2).
      *> (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7726cn.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 LN TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A" OCCURS 3 TIMES
             STEP 2 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
