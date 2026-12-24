      *>--- conformance-case
      *> id: pb8160_numbers_free_positions
      *> rules: [SR-8.10-T3.1, 2002-SR-8.10-T1.37, 2014-SR-8.10-T1.49]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> output-file: {name: pb8160l.txt,
      *>    expected: pb8160_numbers_free_positions.exp}
      *> source-format: fixed
      *>---
      *> kb/Work PB8160 - the control: LINE NUMBERS PLUS 1 is the LINE
      *> clause with its keyword; after NUMBER, after IS and after
      *> NUMBERS itself the COLUMN clause prints no NUMBERS, so the
      *> word is the constant 5, and each ABC begins in column 5.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-F ASSIGN TO "pb8160l.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-F REPORT IS RPT-1.
       WORKING-STORAGE SECTION.
       01  NUMBERS CONSTANT AS 5.
       REPORT SECTION.
       RD  RPT-1.
       01  DET-1 TYPE DETAIL LINE NUMBERS PLUS 1.
           05  COLUMN NUMBER NUMBERS
               PIC X(3) VALUE "ABC".
       01  DET-2 TYPE DETAIL LINE PLUS 1.
           05  COLUMN IS NUMBERS
               PIC X(3) VALUE "ABC".
       01  DET-3 TYPE DETAIL LINE PLUS 1.
           05  COLUMN NUMBERS NUMBERS
               PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT-F
           INITIATE RPT-1
           GENERATE DET-1
           GENERATE DET-2
           GENERATE DET-3
           TERMINATE RPT-1
           CLOSE RPT-F
           DISPLAY "PRINTED"
           STOP RUN.
