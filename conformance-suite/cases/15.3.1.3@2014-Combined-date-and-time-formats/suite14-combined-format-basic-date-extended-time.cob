      *>--- conformance-case
      *> id: suite14-combined-format-basic-date-extended-time
      *> rules: [2014-GR-15.3.1.3-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.3.1.3 p3: "Combinations of basic date formats with
      *> extended time formats, or of extended date formats with basic
      *> time formats, are not allowed."
      *> A basic date format is joined to an extended time format. A
      *> compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W18P83D3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThh:mm:ss" 1 1)
               TO T
           STOP RUN.
