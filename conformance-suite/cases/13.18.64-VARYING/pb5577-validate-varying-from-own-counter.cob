      *>--- conformance-case
      *> id: pb5577-validate-varying-from-own-counter
      *> rules: [SR-13.18.64.3-3, 2014-SR-13.18.64.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.64.3 SR3 (§2002:13.16.62.2 SR3): "Data-name-1
      *> shall not be referenced in arithmetic-expression-1 of the same
      *> VARYING clause". FROM M + 1 names M itself: COBOL9097.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577V3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  ROW   OCCURS 2 VARYING M FROM M + 1.
               10  T PIC 9.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
