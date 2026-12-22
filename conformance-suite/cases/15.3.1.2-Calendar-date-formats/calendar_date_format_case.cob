      *>--- conformance-case
      *> id: calendar_date_format_case
      *> rules: [GR-15.3.1.2-p1]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.1.2 p1 (GR-15.3.1.2-p1): "The
      *> basic calendar date format contains eight characters: four
      *> uppercase 'Y' characters representing the year subfield; two
      *> uppercase 'M' characters representing the month subfield; and
      *> two uppercase 'D' characters representing the day subfield."
      *> A format written with a lowercase Y, M or D is not one of the
      *> calendar date formats and is refused,
      *> while the uppercase format is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFTREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(30).
       PROCEDURE DIVISION.
       MAIN.
      *> The first MOVE is the legal control; the second is the one
      *> violation, refused COBOL1631.
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD" 1000) TO S
           MOVE FUNCTION FORMATTED-DATE("yyyyMMDD" 1000) TO S
           STOP RUN.
