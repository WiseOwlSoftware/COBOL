      *>--- conformance-case
      *> id: pb5577-validate-varying-below-2002
      *> rules: [FMT-13.18.64.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.64 VARYING clause in a data description entry
      *> outside a report group: a clause of the VALIDATE facility's
      *> validation-clauses group (§2023:13.16.2), which COBOL-2002
      *> introduced (§2002:13.16.62). At --std 85 it is refused by its
      *> edition (COBOL0900), and its syntax rules are not asked. From
      *> 2002 the clause is built:
      *> cases/13.18.64-VARYING/pb5577-validate-varying.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577V85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  ROW   OCCURS 2 VARYING K.
               10  T PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
