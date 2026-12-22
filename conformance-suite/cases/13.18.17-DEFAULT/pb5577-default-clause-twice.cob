      *>--- conformance-case
      *> id: pb5577-default-clause-twice
      *> rules: [FMT-13.18.17.2, 2014-FMT-13.16.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The validation-clauses sub-figure of ISO §2023:13.16.2 (ISO/IEC
      *> 1989:2002 §13.14.1) prints "[ default-clause ]", a bracket with
      *> no ellipsis, so an entry admits one DEFAULT clause. The second is
      *> refused at the closed-format screen, COBOL2423 (kb/Work PB5577:
      *> the sub-figure's clauses are counted as elements of the entry).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577D2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-A     PIC 9 DEFAULT 1 DEFAULT 2 DESTINATION OUT-A.
       01 OUT-A       PIC 9.
       PROCEDURE DIVISION.
           VALIDATE IN-REC
           STOP RUN.
