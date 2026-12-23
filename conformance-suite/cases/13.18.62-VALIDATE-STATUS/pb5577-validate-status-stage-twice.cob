      *>--- conformance-case
      *> id: pb5577-validate-status-stage-twice
      *> rules: [FMT-13.18.62.2, 2014-FMT-13.18.62.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.2: the ON phrase is a choice-indicator group,
      *> and §2023:5.2.6.4: "any single alternative shall be specified
      *> only once". (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTWICE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
       01 M PIC X VALIDATE-STATUS "E" WHEN ERROR ON FORMAT FORMAT
            FOR A.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
