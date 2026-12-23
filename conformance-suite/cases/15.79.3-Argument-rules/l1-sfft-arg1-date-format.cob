      *>--- conformance-case
      *> id: l1-sfft-arg1-date-format
      *> rules: [AR-15.79.3-2, 2014-AR-15.74.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.79.3 AR2: "The content of argument-1 shall be either a time
      *> format or a combined date and time format." "YYYYMMDD" is a date
      *> format and neither. The accepted control, with a time and a combined
      *> format, is pb23_week_date_beyond_integer_date_form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SFFTDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(8) VALUE "19950215".
       01 R PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE R =
               FUNCTION SECONDS-FROM-FORMATTED-TIME ("YYYYMMDD" A)
           STOP RUN.
