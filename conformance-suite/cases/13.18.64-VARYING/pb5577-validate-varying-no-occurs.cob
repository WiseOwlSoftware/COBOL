      *>--- conformance-case
      *> id: pb5577-validate-varying-no-occurs
      *> rules: [SR-13.18.64.3-1, 2014-SR-13.18.64.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.64.3 SR1 (§2002:13.16.62.2 SR1): "The data
      *> description entry containing the VARYING clause shall also
      *> contain an OCCURS clause" (outside a report group). A has
      *> none: COBOL9097.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577V1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A     PIC 9 VARYING I.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
