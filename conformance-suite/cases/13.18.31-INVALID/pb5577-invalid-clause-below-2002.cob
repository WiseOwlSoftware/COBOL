      *>--- conformance-case
      *> id: pb5577-invalid-clause-below-2002
      *> rules: [FMT-13.18.31.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.31 INVALID clause, a clause of the VALIDATE
      *> facility's validation-clauses group (§2023:13.16.2), which
      *> COBOL-2002 introduced (§2002:13.16.29). At --std 85 the clause
      *> is refused by name (COBOL0900, naming its introduction).
      *> Written after the entry's VALUE clause, the one reading of
      *> "INVALID WHEN" on an entry that is not level 88: format 5 of
      *> the VALUE clause is level 88's alone (§2023:13.18.63.3 SR33).
      *> From 2002 the clause is built: cases/14.9.50-VALIDATE/
      *> pb5577-validate-relation-stage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577IV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       01 WS-REC.
          05 WS-A PIC 9(4) VALUE 1 INVALID WHEN WS-FLAG = "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "UNREACHABLE".
           STOP RUN.
