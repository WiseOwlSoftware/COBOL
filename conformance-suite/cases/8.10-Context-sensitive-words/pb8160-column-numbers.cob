      *>--- conformance-case
      *> id: pb8160-column-numbers
      *> rules: [SR-8.10-T3.1, 2002-SR-8.10-T1.37, 2014-SR-8.10-T1.49]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8160 - the COLUMN clause permits NUMBERS after
      *> COLUMN, so COLUMN NUMBERS is the plural prefix without a
      *> column number, never the column a constant NUMBERS gives.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-F ASSIGN TO "pb8160h.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-F REPORT IS RPT-1.
       WORKING-STORAGE SECTION.
       01  NUMBERS CONSTANT AS 5.
       REPORT SECTION.
       RD  RPT-1.
       01  DET-1 TYPE DETAIL LINE 1.
           05  COLUMN NUMBERS
               PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT-F
           INITIATE RPT-1
           GENERATE DET-1
           TERMINATE RPT-1
           CLOSE RPT-F
           STOP RUN.
