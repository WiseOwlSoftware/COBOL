      *>--- conformance-case
      *> id: pb7726-function-pointer-with-no-prototype
      *> rules: [FMT-13.18.60.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> USAGE FUNCTION-POINTER names a function prototype
      *> (§2014:13.18.60.1, §2023:13.18.60.2). (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE FUNCTION-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
