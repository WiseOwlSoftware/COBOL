      *>--- conformance-case
      *> id: pb8172-test-numval-c-numeric-item
      *> rules: [AR-15.94.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8172 - the argument rules of TEST-NUMVAL-C are
      *> those of NUMVAL-C from COBOL-2014 (§2014:15.87.2 AR1,
      *> §2023:15.94.3 AR1), "of category alphanumeric or national"
      *> (§2014:15.63.2 AR1, §2023:15.68.3 AR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8172.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N      PIC 9(3).
       01  R      PIC S9(9)V99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION TEST-NUMVAL-C (N).
           STOP RUN.
