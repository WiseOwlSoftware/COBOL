      *>--- conformance-case
      *> id: suite02_report_file_with_every_clause
      *> rules: [FMT-13.4.5.2, 2014-FMT-13.4.4.1,
      *>    2002-FMT-13.3.4.1]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11, A.3-27]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.2 format 3 (§2014:13.4.4.1, §2002:13.3.4.1):
      *> the file description entry of a report file with every
      *> clause of the format: EXTERNAL AS, GLOBAL, BLOCK CONTAINS,
      *> RECORD CONTAINS and CODE-SET, then REPORT IS with one
      *> report and REPORTS ARE with two. The program writes the
      *> three reports and shows LINE-COUNTER of each. A compiler
      *> that lacks a clause in this format refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RFC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "s02rfc1.txt".
           SELECT P2 ASSIGN TO "s02rfc2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 IS EXTERNAL AS "S02RFX" IS GLOBAL
           BLOCK CONTAINS 1 TO 2 RECORDS
           RECORD CONTAINS 40 CHARACTERS
           CODE-SET IS STD
           REPORT IS R1.
       FD  P2 BLOCK CONTAINS 400 CHARACTERS
           RECORD CONTAINS 40 CHARACTERS
           CODE-SET FOR ALPHANUMERIC IS STD
           REPORTS ARE R2 R3.
       WORKING-STORAGE SECTION.
       01  W-LC PIC Z9.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "1".
       RD  R2.
       01  D2 TYPE DETAIL LINE PLUS 2.
           05  COLUMN 1 PIC X VALUE "2".
       RD  R3.
       01  D3 TYPE DETAIL LINE PLUS 3.
           05  COLUMN 1 PIC X VALUE "3".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT P1 P2
           INITIATE R1 R2 R3
           GENERATE D1
           GENERATE D2
           GENERATE D3
           MOVE LINE-COUNTER OF R1 TO W-LC
           DISPLAY "R1 " W-LC
           MOVE LINE-COUNTER OF R2 TO W-LC
           DISPLAY "R2 " W-LC
           MOVE LINE-COUNTER OF R3 TO W-LC
           DISPLAY "R3 " W-LC
           TERMINATE R1 R2 R3
           CLOSE P1 P2
           STOP RUN.
