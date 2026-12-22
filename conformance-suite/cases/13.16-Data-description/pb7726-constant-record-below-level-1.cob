      *>--- conformance-case
      *> id: pb7726-constant-record-below-level-1
      *> rules: [SR-13.16.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The CONSTANT RECORD clause is written in a level-1 entry
      *> (§2014:13.16.2 SR6, §2023:13.16.3 SR6). K is at level 5.
      *> (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 K CONSTANT RECORD.
             10 A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
