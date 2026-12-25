      *>--- conformance-case
      *> id: apply-commit-sort-merge-area
      *> rules: [SR-12.4.6.4.3-11]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: apply-commit-sort-merge-area-control
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR11: "A file or record area that is subject
      *> to an APPLY COMMIT clause shall not be specified with another
      *> file or record area that is not subject to an APPLY COMMIT
      *> clause." The rule holds for each format of the SAME clause. F,
      *> which is subject to the APPLY COMMIT clause, stands in a
      *> sort-merge-area SAME clause with the sort file S, which is
      *> not.
      *> Fails if only the file-area and record-area formats are looked
      *> at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420acsf.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT S ASSIGN TO "m420acss.dat".
       I-O-CONTROL.
<<         SAME SORT AREA FOR S F APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(6).
       SD  S.
       01  S-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
