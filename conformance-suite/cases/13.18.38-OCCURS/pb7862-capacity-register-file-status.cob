      *>--- conformance-case
      *> id: pb7862-capacity-register-file-status
      *> rules: [SR-13.18.38.3-32, 2014-SR-13.18.38.2-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7862. "Data-name-3 shall not be referenced as a
      *> receiving item, except as the operand of a variable-table
      *> format SET statement" (2014 13.18.38.2 SR32, 2023 13.18.38.3
      *> SR32). Each input-output statement stores the I-O status in
      *> the FILE STATUS item (2014 12.4.4.7.3 GR1, 2023 12.4.5.8.4
      *> GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7862F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "F.DAT"
           FILE STATUS IS CAP.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 9.
       PROCEDURE DIVISION.
           STOP RUN.
