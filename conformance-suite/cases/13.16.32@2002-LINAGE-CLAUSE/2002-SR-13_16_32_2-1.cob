      *>--- conformance-case
      *> id: 2002-SR-13_16_32_2-1
      *> rules: [SR-13.18.34.3-2, 2014-SR-13.18.34.2-2,
      *>    2002-SR-13.16.32.2-1, 1985-SR-VII.3.7.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-13_16_32_2-1-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.34.3 SR2: "Data-name-1, data-name-2, data-name-3, and
      *> data-name-4 shall reference elementary unsigned numeric integer
      *> data items." (§2002:13.16.32.2 SR1 and §2014:13.18.34.2 SR2
      *> require the same.)
      *> This leg (unsigned): the operand is a signed item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
<<         LINAGE IS PAGE-LINES LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  PAGE-LINES PIC S9(3) VALUE 60.
       01  PAGE-LINES-U PIC 9(3) VALUE 60.
       PROCEDURE DIVISION.
       MAIN-P0.
           OPEN OUTPUT PRT-FILE
           CLOSE PRT-FILE
           DISPLAY "OK"
           STOP RUN.
