      *>--- conformance-case
      *> id: pb8160-record-varying-bytes-to
      *> rules: [SR-8.10-T1.15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8160 - the RECORD clause of COBOL-2023 permits
      *> BYTES after VARYING, so the word there is the keyword and not
      *> the integer the constant BYTES gives.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160Y.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-1 ASSIGN TO "pb8160y.dat".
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
           DISPLAY "RAN"
           STOP RUN.
