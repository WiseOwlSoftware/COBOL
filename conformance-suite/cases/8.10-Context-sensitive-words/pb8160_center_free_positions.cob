      *>--- conformance-case
      *> id: pb8160_center_free_positions
      *> rules: [SR-8.10-T1.18, 2002-SR-8.10-T1.9, 2014-SR-8.10-T1.12]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> output-file: {name: pb8160k.txt,
      *>    expected: pb8160_center_free_positions.exp}
      *> source-format: fixed
      *>---
      *> kb/Work PB8160 - the control: after IS and after the
      *> alignment word itself the COLUMN clause prints no CENTER, so
      *> the word is the constant 5. COLUMN IS CENTER puts the first
      *> character in column 5; COLUMN CENTER CENTER centers ABC on
      *> column 5, so it begins in column 4 (§2002:13.16.14.3 GR6d,
      *> §2014:13.18.14.3 GR6d, §2023:13.18.14.4 GR6d).
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-F ASSIGN TO "pb8160k.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-F REPORT IS RPT-1.
       WORKING-STORAGE SECTION.
       01  CENTER CONSTANT AS 5.
       REPORT SECTION.
       RD  RPT-1.
       01  DET-1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN IS CENTER
               PIC X(3) VALUE "ABC".
       01  DET-2 TYPE DETAIL LINE PLUS 1.
           05  COLUMN CENTER CENTER
               PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT-F
           INITIATE RPT-1
           GENERATE DET-1
           GENERATE DET-2
           TERMINATE RPT-1
           CLOSE RPT-F
           DISPLAY "PRINTED"
           STOP RUN.
