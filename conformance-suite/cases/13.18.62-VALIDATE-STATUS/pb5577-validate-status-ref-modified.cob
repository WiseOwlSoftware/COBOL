      *>--- conformance-case
      *> id: pb5577-validate-status-ref-modified
      *> rules: [SR-13.18.62.3-5, 2014-SR-13.18.62.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR5: "Identifier-2 shall not be
      *> reference-modified." (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSREFMOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X(4).
       01 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A (1:2).
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
