      *>--- conformance-case
      *> id: suite14-formatted-date-combined-format
      *> rules: [2014-AR-15.35.2-2, AR-15.39.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.35.2 AR2: "The content of argument-1 shall be a date
      *> format."
      *> The format is a combined date and time format, which is no date
      *> format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WVUMU0R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDDThhmmss" 1) TO T
           STOP RUN.
