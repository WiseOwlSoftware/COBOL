      *>--- conformance-case
      *> id: global-fd-of-the-second-file-with-same-record-area
      *> rules: [SR-13.18.27.3-2, 2014-SR-13.18.27.2-2,
      *>    2002-SR-13.16.25.2-2, 1985-SR-X.4.6.3-3]
      *> flag: {kind: syntax, at: {from: 85},
      *>    conflict: "the SAME RECORD AREA entry and the file
      *>    description entry of F2, which has the GLOBAL clause"}
      *> control: same_record_area_of_files_without_global_fd
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR2: "If the SAME RECORD AREA clause is
      *> specified for several files, the record description entries or
      *> the file description entries for these files shall not include
      *> the GLOBAL clause."
      *> The second file of the SAME RECORD AREA clause has a GLOBAL
      *> clause in its file description entry; the first has none. Fails
      *> if only the first file of the clause is looked at.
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
       01  F1-REC PIC X(6).
<<     FD  F2 IS GLOBAL.
       01  F2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
