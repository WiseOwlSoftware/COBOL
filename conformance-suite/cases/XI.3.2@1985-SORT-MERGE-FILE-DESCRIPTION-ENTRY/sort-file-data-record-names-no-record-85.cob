      *>--- conformance-case
      *> id: sort-file-data-record-names-no-record-85
      *> rules: [1985-GR-XI.3.2.4-1]
      *> flag: {kind: syntax, at: [85], why: "the clause and the
      *>    record description entries after it decide it"}
      *> control: sort-file-data-record-names-no-record-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.3.2.4 GR1: the clause "is the same as the DATA RECORDS
      *> clause for the Sequential I-O module", whose §1985:VII.3.5.3 SR1
      *> says: "Data-name-1 is the name of a data record and must have an
      *> 01 level-number record description, with the same name,
      *> associated with it." SORT-FILE has the record SORT-REC and none
      *> of the name SORT-RAC. A compiler that checks the clause in a file
      *> description entry only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21DF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "M21DF.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE
<<         DATA RECORD IS SORT-RAC.
       01  SORT-REC.
           05  SORT-K PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
