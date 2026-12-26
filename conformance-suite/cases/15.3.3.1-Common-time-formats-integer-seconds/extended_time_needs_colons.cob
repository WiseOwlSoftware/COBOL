      *>--- conformance-case
      *> id: extended_time_needs_colons
      *> rules: [GR-15.3.3.1-p2, 2014-GR-15.3.1.2.1.1-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.3.1 p2 (GR-15.3.3.1-p2): "The
      *> extended common time format with integer seconds representation
      *> contains eight characters: two lowercase 'h' characters
      *> representing the hours subfield; a colon character; two
      *> lowercase 'm' characters representing the minutes subfield; a
      *> colon character; and two lowercase 's' characters"
      *> Data without colons is rejected for an extended time format, and
      *> so is data that lacks the second one alone: the first character
      *> in error is the sixth.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC ZZ9.
       01 S PIC X(30).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss"
               "23:59:59") TO R
           DISPLAY "COL=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss"
               "235959xx") TO R
           DISPLAY "NOCOL=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss"
               "23:59x59") TO R
           DISPLAY "NOCOL2=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss"
               "12:00:00") TO R
           DISPLAY "BASCOL=" R
           STOP RUN.
