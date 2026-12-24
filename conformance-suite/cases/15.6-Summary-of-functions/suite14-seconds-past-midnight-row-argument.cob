      *>--- conformance-case
      *> id: suite14-seconds-past-midnight-row-argument
      *> rules: [2014-RV-15.6-T22.69, RV-15.6-T21.74]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 69: "Num | Seconds past midnight as
      *> provided by the system"
      *> The table lists no argument for the function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1GA8SZI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5)V9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION SECONDS-PAST-MIDNIGHT(1)
           STOP RUN.
