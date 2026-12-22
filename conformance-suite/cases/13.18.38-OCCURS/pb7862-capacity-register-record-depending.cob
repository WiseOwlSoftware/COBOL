      *>--- conformance-case
      *> id: pb7862-capacity-register-record-depending
      *> rules: [SR-13.18.38.3-32, 2014-SR-13.18.38.2-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7862. "Data-name-3 shall not be referenced as a
      *> receiving item, except as the operand of a variable-table
      *> format SET statement" (2014 13.18.38.2 SR32, 2023 13.18.38.3
      *> SR32). A successful READ stores the size of the record in the
      *> DEPENDING ON item (2014 13.18.43.3 GR15, 2023 13.18.43.4
      *> GR15).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7862V.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "F.DAT"
           ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD VARYING FROM 1 TO 9 DEPENDING ON CAP.
       01 R PIC X(9).
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 9.
       PROCEDURE DIVISION.
           STOP RUN.
