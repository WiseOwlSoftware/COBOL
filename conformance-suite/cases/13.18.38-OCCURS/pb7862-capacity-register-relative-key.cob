      *>--- conformance-case
      *> id: pb7862-capacity-register-relative-key
      *> rules: [SR-13.18.38.3-32, 2014-SR-13.18.38.2-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7862. "Data-name-3 shall not be referenced as a
      *> receiving item, except as the operand of a variable-table
      *> format SET statement" (2014 13.18.38.2 SR32, 2023 13.18.38.3
      *> SR32). A READ statement moves the relative record number to
      *> the RELATIVE KEY item (2014 14.9.29.3 GR23, 2023 14.9.30.4
      *> GR25).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7862K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "F.DAT"
           ORGANIZATION RELATIVE ACCESS DYNAMIC
           RELATIVE KEY IS CAP.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 9.
       PROCEDURE DIVISION.
           STOP RUN.
