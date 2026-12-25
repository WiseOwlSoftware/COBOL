      *>--- conformance-case
      *> id: report-records-of-one-name-are-internal-85
      *> rules: [1985-GR-X.1.3.4-p8]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.4 p8: "described in the Linkage, Communication, and
      *> Report Sections of a program are always considered to be
      *> internal to the program describing that data"
      *> TRPA and TRPB, compiled separately, describe the same
      *> report-name R1 with the sum counter TOT. TRPA has generated one
      *> detail with N = 4 when it calls TRPB, which generates three
      *> details with N = 7 for its own R1: its TOT is 21 and its
      *> LINE-COUNTER 3: the first detail of a page without a FIRST
      *> DETAIL phrase stands on line 1. After the CALL the TOT of TRPA
      *> is still 4 and its LINE-COUNTER 1.
      *> A compiler that keeps one report for the name prints 21 or 0
      *> for TRPA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRPA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "TRPA.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 4.
       01  E PIC Z9.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE N.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  TOT COLUMN 1 PIC 99 SUM N.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT RPTF.
           INITIATE R1.
           GENERATE DET.
           CALL "TRPB".
           MOVE TOT TO E.
           DISPLAY "A TOT=" E.
           MOVE LINE-COUNTER TO E.
           DISPLAY "A LC=" E.
           TERMINATE R1.
           CLOSE RPTF.
           STOP RUN.
       END PROGRAM TRPA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRPB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "TRPB.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 7.
       01  E PIC Z9.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE N.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  TOT COLUMN 1 PIC 99 SUM N.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT RPTF.
           INITIATE R1.
           GENERATE DET.
           GENERATE DET.
           GENERATE DET.
           MOVE TOT TO E.
           DISPLAY "B TOT=" E.
           MOVE LINE-COUNTER TO E.
           DISPLAY "B LC=" E.
           TERMINATE R1.
           CLOSE RPTF.
           EXIT PROGRAM.
       END PROGRAM TRPB.
