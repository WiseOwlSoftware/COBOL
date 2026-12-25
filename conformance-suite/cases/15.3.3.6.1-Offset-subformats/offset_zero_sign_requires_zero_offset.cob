      *>--- conformance-case
      *> id: offset_zero_sign_requires_zero_offset
      *> rules: [GR-15.3.3.6.1-p4, GR-15.3.3.6.1-p5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.3.6.1 p4 (GR-15.3.3.6.1-p4): "If
      *> the data contains a zero in that character position, the
      *> offset-hours and offset-minutes subfields of the data shall
      *> both contain zero."
      *> A zero sign is accepted only with zero offset subfields.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC ZZ9.
       01 S PIC X(30).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm"
               "23595900000") TO R
           DISPLAY "ZERO=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm"
               "23595900100") TO R
           DISPLAY "ZHOUR=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm"
               "23595900001") TO R
           DISPLAY "ZMIN=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss+hh:mm"
               "23:59:59000:00") TO R
           DISPLAY "XZERO=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss+hh:mm"
               "23:59:59001:00") TO R
           DISPLAY "XHOUR=" R
           STOP RUN.
