      *>--- conformance-case
      *> id: g85-sort-file-without-record
      *> rules: [1985-SR-XI.3.2.3-3, 1985-FMT-IV.6.3.2.2.1]
      *> flag: {kind: syntax, at: [85]}
      *> control: g85-sort-file-without-record-control
      *> source-format: fixed
      *>---
      *> §1985:XI.3.2.3 SR3 - "One or more record description entries
      *> must follow the sort-merge file description entry": none
      *> follows the marked entry, and no statement names the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTREFKB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
<<     SD  SORT-FILE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "CONTROL".
           STOP RUN.
