*>--- conformance-case
*> id: pb7705-constant-record-present-when
*> rules: [SR-13.16.3-13, 2014-SR-13.16.2-13]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7705. SR13 of the data description entry (§2014:13.16.2, §2023:13.16.3): "The ANY LENGTH, BASED, BLANK WHEN ZERO, DYNAMIC
      *> LENGTH, select-when, SYNCHRONIZED, and TYPEDEF clauses and validation-clauses shall not be specified in the same data
      *> description entry with the CONSTANT RECORD clause, or in any data description entry subordinate to" it. The clause begins
      *> in COBOL-2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7705E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       01 C CONSTANT RECORD.
          05 X PIC X VALUE "1" PRESENT WHEN W = "1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY C
           STOP RUN.
