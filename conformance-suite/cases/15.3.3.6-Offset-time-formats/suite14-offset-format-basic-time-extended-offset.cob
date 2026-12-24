      *>--- conformance-case
      *> id: suite14-offset-format-basic-time-extended-offset
      *> rules: [2014-GR-15.3.1.2.4-p1, GR-15.3.3.6-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.3.1.2.4 p1: "Basic and extended offset time formats
      *> consist of basic and extended common time formats followed by
      *> an offset subformat."
      *> A basic common time format is followed by the extended offset
      *> subformat. A compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WUE64FV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hh:mm" 3600 60)
               TO T
           STOP RUN.
