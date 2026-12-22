      *>--- conformance-case
      *> id: pb7726-constant-record-dynamic-table
      *> rules: [SR-13.18.38.3-33]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A dynamic-capacity table is not written in a constant record
      *> (§2014:13.18.38.2 SR33, §2023:13.18.38.3 SR33). (kb/Work
      *> PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 T OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 5.
             10 E PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
