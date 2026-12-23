      *>--- conformance-case
      *> id: pb5577-validate-status-zero-length
      *> rules: [SR-13.18.62.3-2, 2014-SR-13.18.62.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR2: "Literal-1 shall not be a zero-length
      *> literal." (COBOL-2002 has no zero-length literal: it is refused
      *> there by its edition.) (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
       01 M PIC X VALIDATE-STATUS "" WHEN ERROR FOR A.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
