      *>--- conformance-case
      *> id: offset_sign_characters
      *> rules: [GR-15.3.3.6.1-p3, GR-15.3.3.6.1-3,
      *>    2014-GR-15.3.1.2.4.1-p3, 2014-GR-15.3.1.2.4.1-3,
      *>    2014-GR-15.3.1.2.5-p3, GR-15.3.3.6.2-p3,
      *>    2014-GR-15.3.1.2.5-p4, GR-15.3.3.6.2-p4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.3.6.1 p3 (GR-15.3.3.6.1-p3): "In
      *> the data associated with an offset subformat, the character
      *> position that corresponds to the plus sign in the subformat
      *> shall contain one of the following values;"
      *> The offset sign position takes plus, minus or zero; a zero sign
      *> is accepted and any other character rejected, in the basic
      *> and in the extended format, where the sign is character 9.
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
               "235959+0100") TO R
           DISPLAY "PLUS=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm"
               "235959-0100") TO R
           DISPLAY "MINUS=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm"
               "23595900000") TO R
           DISPLAY "ZERO=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm"
               "235959 0000") TO R
           DISPLAY "SPACE=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm"
               "235959Z0000") TO R
           DISPLAY "Z=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss+hh:mm"
               "23:59:59-01:00") TO R
           DISPLAY "XMINUS=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss+hh:mm"
               "23:59:59 00:00") TO R
           DISPLAY "XSPACE=" R
           STOP RUN.
