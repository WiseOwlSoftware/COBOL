      *>--- conformance-case
      *> id: pb7726-constant-record-redefines
      *> rules: [SR-13.16.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> REDEFINES and CONSTANT RECORD are not written in one entry
      *> (§2014:13.16.2 SR3, §2023:13.16.3 SR3). (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC X.
       01 K REDEFINES B CONSTANT RECORD.
          05 A PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
