      *>--- conformance-case
      *> id: offset_extended_needs_colon
      *> rules: [GR-15.3.3.6.1-p6, 2014-GR-15.3.1.2.4.1-p6,
      *>    2014-GR-15.3.1.2.5-p2, GR-15.3.3.6.2-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.3.6.1 p6 (GR-15.3.3.6.1-p6): "The
      *> colon character in the offset subformat of an extended offset
      *> time format appears in the data associated with the format."
      *> Data without the offset colon is rejected for an extended
      *> offset format, and so is data without the first or the second
      *> colon of the common time portion (§2023:15.3.3.6.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC ZZ9.
       01 S PIC X(30).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss+hh:mm"
               "23:59:59+23:59") TO R
           DISPLAY "COL=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss+hh:mm"
               "23:59:59+2359x") TO R
           DISPLAY "NOCOL=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss+hh:mm"
               "23-59:59+23:59") TO R
           DISPLAY "FIRST=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss+hh:mm"
               "23:59-59+23:59") TO R
           DISPLAY "SECOND=" R
           STOP RUN.
