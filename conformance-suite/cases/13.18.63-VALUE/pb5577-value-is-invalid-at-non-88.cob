      *>--- conformance-case
      *> id: pb5577-value-is-invalid-at-non-88
      *> rules: [SR-13.18.63.3-33, FMT-13.18.31.2,
      *>    2014-SR-13.18.63.2-28]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.3 SR33: "Formats 3 and 5 may be specified
      *> only when the level-number of the subject of the entry is 88."
      *> "IS INVALID" after a VALUE clause is format 5's phrase and no
      *> clause of a level-05 entry, so it is refused (COBOL2167). Only
      *> "INVALID WHEN condition-1" there is the INVALID clause
      *> (§2023:13.18.31; cases/14.9.50-VALIDATE/
      *> pb5577-validate-relation-stage), its one conforming reading.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577VI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-A PIC X VALUE "A" IS INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "UNREACHABLE".
           STOP RUN.
