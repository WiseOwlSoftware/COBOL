      *>--- conformance-case
      *> id: suite14-test-formatted-datetime-national-format
      *> rules: [2014-AR-15.85.2-3, AR-15.92.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.85.2 AR3: "Argument-2 shall be of the same type as
      *> argument-1."
      *> The format is national and the data is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1NQGZJ0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(8) VALUE "20240101".
       01 R PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R =
               FUNCTION TEST-FORMATTED-DATETIME(N"YYYYMMDD" A)
           STOP RUN.
