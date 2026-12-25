      *>--- conformance-case
      *> id: r85-same-sort-merge-area-no-sort-file
      *> rules: [1985-GR-XI.2.5.4-2, 1985-SR-XI.2.5.3-3]
      *> flag: {kind: syntax, at: [85], why: "the description entries
      *>    of the files are in the program"}
      *> control: r85-same-sort-merge-area-no-sort-file-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.4 GR2: "If the SAME SORT AREA or SAME SORT-MERGE
      *> AREA clause is used, at least one of the file-names must
      *> represent a sort or merge file." Both files of the SAME
      *> SORT-MERGE AREA clause have a file description entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7G03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R7ESMA1".
           SELECT F2 ASSIGN TO "R7ESMA2".
           SELECT S1 ASSIGN TO "R7ESMAS".
       I-O-CONTROL.
<<         SAME SORT-MERGE AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6).
       FD  F2.
       01  F2-REC PIC X(6).
       SD  S1.
       01  S1-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
