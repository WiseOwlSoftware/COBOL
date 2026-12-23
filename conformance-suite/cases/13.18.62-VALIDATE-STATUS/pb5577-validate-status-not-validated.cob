      *>--- conformance-case
      *> id: pb5577-validate-status-not-validated
      *> rules: [SR-13.18.62.3-4, 2014-SR-13.18.62.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR4: "The data item referenced by identifier-2
      *> shall be the operand of a VALIDATE statement, or shall be
      *> subordinate to such an item." No VALIDATE statement names
      *> OTHER-REC or B. (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSNOTVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
       01 OTHER-REC.
          05 B PIC 9.
       01 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR B.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
