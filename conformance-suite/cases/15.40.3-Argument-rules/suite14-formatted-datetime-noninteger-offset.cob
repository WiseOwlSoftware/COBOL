      *>--- conformance-case
      *> id: suite14-formatted-datetime-noninteger-offset
      *> rules: [2014-AR-15.36.2-5, AR-15.40.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.36.2 AR5: "Argument-4 is an integer specifying the
      *> offset from UTC expressed in minutes."
      *> Argument-4 is 1.5, which is no integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W4Z4ODN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE
               FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmssZ" 1 1 1.5)
               TO T
           STOP RUN.
