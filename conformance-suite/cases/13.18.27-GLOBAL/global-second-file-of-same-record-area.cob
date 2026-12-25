      *>--- conformance-case
      *> id: global-second-file-of-same-record-area
      *> rules: [SR-13.18.27.3-2, 2014-SR-13.18.27.2-2,
      *>    2002-SR-13.16.25.2-2]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the SAME
      *>    RECORD AREA entry and the file description entry of F2"}
      *> control: same_record_area_of_two_files_neither_global
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR2 (§2014:13.18.27.2 SR2, §2002:13.16.25.2
      *> SR2): "If the SAME RECORD AREA clause is specified for several
      *> files, the record description entries or the file description
      *> entries for these files shall not include the GLOBAL clause."
      *> The first file of the clause has no GLOBAL clause, the second
      *> has one. A compiler that checks only the first file-name
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRAGL2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "sragl2a.dat".
           SELECT F2 ASSIGN TO "sragl2b.dat".
       I-O-CONTROL.
<<         SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6).
<<     FD  F2 IS GLOBAL.
       01  F2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
