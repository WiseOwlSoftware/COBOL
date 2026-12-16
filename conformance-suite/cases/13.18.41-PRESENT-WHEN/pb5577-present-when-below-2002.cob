      *>--- conformance-case
      *> id: pb5577-present-when-below-2002
      *> rules: [FMT-13.18.41.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.41 PRESENT WHEN clause, format 2 (validation),
      *> a clause of the VALIDATE facility's validation-clauses group
      *> (§2023:13.16.2), which COBOL-2002 introduced (§2002:13.16.39).
      *> At --std 85 the clause is refused by name (COBOL0900, naming
      *> its introduction). From 2002 the clause is built:
      *> cases/13.18.41-PRESENT-WHEN/pb5577-validate-present-when.
      *> Format 1, the report writer's, is a separate case:
      *> present-when-at-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577PW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F PIC 9.
       01 WS-REC.
          05 WS-A PIC X(4) PRESENT WHEN WS-F = 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "UNREACHABLE".
           STOP RUN.
