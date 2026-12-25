      *>--- conformance-case
      *> id: same_record_area_of_files_without_global_record
      *> rules: [SR-13.18.27.3-2, 2014-SR-13.18.27.2-2,
      *>    2002-SR-13.16.25.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR2: "If the SAME RECORD AREA clause is
      *> specified for several files, the record description entries or
      *> the file description entries for these files shall not include
      *> the GLOBAL clause."
      *> The control of global-record-with-same-record-area: the same
      *> program with the violation removed (no SAME RECORD AREA clause
      *> names the files).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C111.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c5l004a.dat".
           SELECT F2 ASSIGN TO "c5l004b.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6) IS GLOBAL.
       FD  F2.
       01  F2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
