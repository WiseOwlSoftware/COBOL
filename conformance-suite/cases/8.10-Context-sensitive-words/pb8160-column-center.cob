      *>--- conformance-case
      *> id: pb8160-column-center
      *> rules: [SR-8.10-T1.18, 2002-SR-8.10-T1.9, 2014-SR-8.10-T1.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8160 - the COLUMN clause permits CENTER after
      *> COLUMN, so COLUMN CENTER is the alignment without a column
      *> number, never the column a constant CENTER gives.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-F ASSIGN TO "pb8160f.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-F REPORT IS RPT-1.
       WORKING-STORAGE SECTION.
       01  CENTER CONSTANT AS 5.
       REPORT SECTION.
       RD  RPT-1.
       01  DET-1 TYPE DETAIL LINE 1.
           05  COLUMN CENTER
               PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT-F
           INITIATE RPT-1
           GENERATE DET-1
           TERMINATE RPT-1
           CLOSE RPT-F
           STOP RUN.
