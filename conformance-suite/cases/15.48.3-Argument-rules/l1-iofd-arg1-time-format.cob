      *>--- conformance-case
      *> id: l1-iofd-arg1-time-format
      *> rules: [AR-15.48.3-2, 2014-AR-15.44.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.48.3 AR2: "The content of argument-1 shall be either a date
      *> format or a combined date and time format." "hhmmss" is a time format
      *> and neither. The accepted control, with a date and a combined format,
      *> is pb23_week_date_beyond_integer_date_form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IOFDTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(8) VALUE "19950215".
       01 R PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE R =
               FUNCTION INTEGER-OF-FORMATTED-DATE ("hhmmss" A)
           STOP RUN.
