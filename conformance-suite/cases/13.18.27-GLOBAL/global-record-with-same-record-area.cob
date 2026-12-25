      *>--- conformance-case
      *> id: global-record-with-same-record-area
      *> rules: [SR-13.18.27.3-2, 2014-SR-13.18.27.2-2,
      *>    2002-SR-13.16.25.2-2, 1985-SR-X.4.6.3-3]
      *> flag: {kind: syntax, at: {from: 85}, conflict: "the SAME RECORD AREA entry and the record description entry F1-REC, which has the GLOBAL clause"}
      *> control: same_record_area_of_files_without_global_record
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR2: "If the SAME RECORD AREA clause is
      *> specified for several files, the record description entries or
      *> the file description entries for these files shall not include
      *> the GLOBAL clause."
      *> A record of a file of a SAME RECORD AREA clause has a GLOBAL
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5L004.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c5l004a.dat".
           SELECT F2 ASSIGN TO "c5l004b.dat".
       I-O-CONTROL.
<<         SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
<<     01  F1-REC PIC X(6) IS GLOBAL.
       FD  F2.
       01  F2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
