      *>--- conformance-case
      *> id: pb5577-validate-status-variable-subscript
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR7 a): "Only literal subscripts may be
      *> specified." (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSVARSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 REC.
          05 T PIC 9 OCCURS 3.
       01 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR T (I).
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
