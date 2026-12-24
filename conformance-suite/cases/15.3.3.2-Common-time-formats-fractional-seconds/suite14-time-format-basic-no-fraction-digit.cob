      *>--- conformance-case
      *> id: suite14-time-format-basic-no-fraction-digit
      *> rules: [2014-GR-15.3.1.2.1.2-p1, GR-15.3.3.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.3.1.2.1.2 p1: "at least one lowercase 's' character
      *> representing a digit in the decimal fraction portion of the
      *> seconds subfield"
      *> The basic format ends at its decimal separator. A compiler that
      *> accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W184KV8L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME("hhmmss." 1)
               TO T
           STOP RUN.
