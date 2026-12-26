      *>--- conformance-case
      *> id: report-open-no-rewind-before-another-file-85
      *> rules: [1985-FMT-XIII.4.5.2]
      *> accept: [85]
      *> requires: [A.3-33, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.5.2: OPEN OUTPUT {file-name-1 [WITH NO REWIND]}
      *> ... : the phrase belongs to one file-name, so another
      *> file-name may follow it in the same OUTPUT phrase.
      *> The OPEN of PRT1 is successful: 00, or 07 where the file is
      *> not on a reel (§1985:VII.1.3.5 GRL2.1d), so the first digit is
      *> shown. PRT2 has no such phrase: 00. Each of the two files then
      *> takes its report and is closed, 00.
      *> Fails if the phrase is taken only once, after the last
      *> file-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWNRW2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "RWNRW2A.TXT"
               FILE STATUS IS ST1.
           SELECT PRT2 ASSIGN TO "RWNRW2B.TXT"
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1 REPORT IS R1.
       FD  PRT2 REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX VALUE "??".
       01  ST2 PIC XX VALUE "??".
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "ONE".
       RD  R2.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT1 WITH NO REWIND PRT2.
           DISPLAY "OPEN " ST1 (1:1) " " ST2.
           INITIATE R1 R2.
           GENERATE D1.
           GENERATE D2.
           TERMINATE R1 R2.
           CLOSE PRT1 PRT2.
           DISPLAY "CLOSE " ST1 " " ST2.
           STOP RUN.
