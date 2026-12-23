      *>--- conformance-case
      *> id: pb8160_record_varying_bytes_free_position
      *> rules: [SR-8.10-T1.15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> kb/Work PB8160 - the control at COBOL-2023: after FROM the
      *> RECORD clause prints no BYTES, so the first BYTES is the
      *> constant 5 and the second the keyword.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB81601.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-1 ASSIGN TO "pb81601.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F-1
           RECORD VARYING FROM BYTES TO 9 BYTES.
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
