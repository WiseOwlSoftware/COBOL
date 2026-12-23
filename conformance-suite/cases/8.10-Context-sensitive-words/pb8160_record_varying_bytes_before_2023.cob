      *>--- conformance-case
      *> id: pb8160_record_varying_bytes_before_2023
      *> rules: [GR-8.10-p1, 2002-GR-8.10-p1, 2014-GR-8.10-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB8160 - the control: BYTES is in the list of
      *> COBOL-2023 alone (§2023:E.3.3 item 13), so at COBOL-2002 and
      *> COBOL-2014 it is the constant 5, the minimum record size.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160Z.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-1 ASSIGN TO "pb8160z.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F-1
           RECORD IS VARYING BYTES TO 9.
       01  R-1.
           05  R-A PIC X(5).
           05  R-B PIC X OCCURS 0 TO 4 DEPENDING ON D-1.
       WORKING-STORAGE SECTION.
       01  BYTES CONSTANT AS 5.
       01  D-1 PIC 9 VALUE 1.
       01  D-2 PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-1
           CLOSE F-1
           DISPLAY "RAN"
           STOP RUN.
